import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_restou/models/admin_statistics.dart';
import 'package:smart_restou/models/menu_item.dart';
import 'package:smart_restou/models/reservation.dart';
import 'package:smart_restou/services/api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('login sends the API payload and parses the user', () async {
    final service = ApiService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, endsWith('/auth/login'));
        expect(jsonDecode(request.body), {
          'email': 'user@example.com',
          'motDePasse': 'secret123',
        });
        return http.Response(
          jsonEncode({
            'id': 'user-1',
            'nom': 'Étudiant',
            'email': 'user@example.com',
            'role': 'etudiant',
            'accessToken': 'test-access-token',
          }),
          200,
        );
      }),
    );

    final user = await service.login('user@example.com', 'secret123');

    expect(user?.id, 'user-1');
    expect(user?.isAdmin, isFalse);
  });

  test('restores a remembered user through the users endpoint', () async {
    final service = ApiService(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, endsWith('/utilisateurs/user-1'));
        expect(request.headers['authorization'], 'Bearer saved-token');
        return http.Response(
          jsonEncode({
            'id': 'user-1',
            'nom': 'Admin',
            'email': 'admin@example.com',
            'role': 'admin',
          }),
          200,
        );
      }),
    );
    await service.rememberUser('user-1');
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('smart_restou_access_token', 'saved-token');

    final user = await service.restoreSession();

    expect(user?.isAdmin, isTrue);
  });

  test('uses the login access token for protected admin operations', () async {
    var requestCount = 0;
    final service = ApiService(
      client: MockClient((request) async {
        requestCount++;
        if (requestCount == 1) {
          return http.Response(
            jsonEncode({
              'id': 'admin-1',
              'nom': 'Admin',
              'email': 'admin@example.com',
              'role': 'admin',
              'accessToken': 'admin-token',
            }),
            200,
          );
        }
        expect(request.headers['authorization'], 'Bearer admin-token');
        expect(request.method, 'POST');
        return http.Response('{"id":"menu-2"}', 201);
      }),
    );

    await service.login('admin@example.com', 'secret123');
    await service.createMenu(
      MenuItem(
        id: '',
        name: 'Nouveau plat',
        description: 'Description',
        diet: 'Standard',
        type: 'Menu du jour',
        date: DateTime(2026, 11, 23),
      ),
    );
  });

  test(
    'menu list and create requests use the documented JSON fields',
    () async {
      final service = ApiService(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            expect(request.url.path, endsWith('/menus'));
            return http.Response(
              jsonEncode([
                {
                  'id': 'menu-1',
                  'nom': 'Riz aux légumes',
                  'description': 'Plat du jour',
                  'regime': 'Vegan',
                  'type': 'Menu semaine',
                  'date': '2026-11-23',
                  'disponible': true,
                  'image': null,
                },
              ]),
              200,
            );
          }

          expect(request.method, 'POST');
          expect(request.url.path, endsWith('/menus'));
          expect(jsonDecode(request.body), {
            'nom': 'Nouveau plat',
            'description': 'Description',
            'regime': 'Standard',
            'type': 'Menu semaine',
            'date': '2026-11-23',
            'disponible': true,
            'image': null,
          });
          return http.Response('{"id":"menu-2"}', 201);
        }),
      );

      final menus = await service.getMenus();
      expect(menus.single.type, 'Menu semaine');
      await service.createMenu(
        MenuItem(
          id: '',
          name: 'Nouveau plat',
          description: 'Description',
          diet: 'Standard',
          type: 'Menu de la semaine',
          date: DateTime(2026, 11, 23),
        ),
      );
    },
  );

  test(
    'menu list falls back to the last saved response while offline',
    () async {
      var online = true;
      final service = ApiService(
        client: MockClient((request) async {
          if (!online) {
            throw http.ClientException('offline', request.url);
          }
          return http.Response(
            jsonEncode([
              {
                'id': 'menu-1',
                'nom': 'Riz aux légumes',
                'description': 'Plat du jour',
                'regime': 'Vegan',
                'type': 'Menu semaine',
                'date': '2026-11-23',
                'disponible': true,
                'image': null,
              },
            ]),
            200,
          );
        }),
      );

      expect((await service.getMenus()).single.id, 'menu-1');
      expect(service.isShowingCachedMenus, isFalse);

      online = false;
      expect((await service.getMenus()).single.id, 'menu-1');
      expect(service.isShowingCachedMenus, isTrue);
    },
  );

  test(
    'reservations are sent to the API and cached per signed-in user',
    () async {
      var requestCount = 0;
      var online = true;
      final service = ApiService(
        client: MockClient((request) async {
          requestCount++;
          if (!online) {
            throw http.ClientException('offline', request.url);
          }
          if (requestCount == 1) {
            return http.Response(
              jsonEncode({
                'id': 'student-1',
                'nom': 'Étudiant',
                'email': 'student@example.com',
                'role': 'etudiant',
                'accessToken': 'student-token',
              }),
              200,
            );
          }
          if (request.method == 'GET') {
            expect(request.url.path, endsWith('/reservations'));
            expect(request.headers['authorization'], 'Bearer student-token');
            return http.Response('[]', 200);
          }
          expect(request.method, 'POST');
          expect(request.url.path, endsWith('/reservations'));
          expect(request.headers['authorization'], 'Bearer student-token');
          expect(jsonDecode(request.body), {
            'dateTime': '2026-11-30T18:00:00.000Z',
            'guestCount': 2,
            'restaurantName': 'Resto U Central',
          });
          return http.Response(
            jsonEncode({
              'id': 'reservation-1',
              'dateTime': '2026-11-30T18:00:00.000Z',
              'guestCount': 2,
              'restaurantName': 'Resto U Central',
            }),
            201,
          );
        }),
      );

      await service.login('student@example.com', 'secret123');
      expect(await service.getReservations(), isEmpty);
      final saved = await service.createReservation(
        Reservation(dateTime: DateTime.utc(2026, 11, 30, 18), guestCount: 2),
      );

      expect(saved.id, 'reservation-1');
      online = false;
      expect((await service.getReservations()).single.id, 'reservation-1');
      expect(service.isShowingCachedReservations, isTrue);
    },
  );

  test('admin statistics are fetched with the authenticated session', () async {
    var requestCount = 0;
    final service = ApiService(
      client: MockClient((request) async {
        requestCount++;
        if (requestCount == 1) {
          return http.Response(
            jsonEncode({
              'id': 'admin-1',
              'nom': 'Admin',
              'email': 'admin@example.com',
              'role': 'admin',
              'accessToken': 'admin-token',
            }),
            200,
          );
        }
        expect(request.method, 'GET');
        expect(request.url.path, endsWith('/admin/statistics'));
        expect(request.headers['authorization'], 'Bearer admin-token');
        return http.Response(
          jsonEncode({
            'totalUsers': 4,
            'totalMenus': 8,
            'availableMenus': 6,
            'totalReservations': 5,
            'confirmedReservations': 3,
            'completedReservations': 1,
            'cancelledReservations': 1,
          }),
          200,
        );
      }),
    );

    await service.login('admin@example.com', 'secret123');
    final statistics = await service.getAdminStatistics();

    expect(statistics, isA<AdminStatistics>());
    expect(statistics.totalUsers, 4);
    expect(statistics.availableMenus, 6);
    expect(statistics.confirmedReservations, 3);
  });
}
