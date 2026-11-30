import 'package:smart_restou/models/admin_statistics.dart';
import 'package:smart_restou/models/app_user.dart';
import 'package:smart_restou/models/menu_item.dart';
import 'package:smart_restou/models/reservation.dart';

abstract interface class SmartRestoApi {
  bool get isShowingCachedMenus;
  bool get isShowingCachedReservations;
  Future<AppUser?> restoreSession();
  Future<AppUser?> login(String email, String password);
  Future<void> signup(String name, String email, String password);
  Future<void> rememberUser(String? userId);
  Future<void> logout();
  Future<List<MenuItem>> getMenus();
  Future<void> createMenu(MenuItem menu);
  Future<void> deleteMenu(String id);
  Future<List<Reservation>> getReservations();
  Future<Reservation> createReservation(Reservation reservation);
  Future<AdminStatistics> getAdminStatistics();
}
