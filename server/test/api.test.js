const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const request = require('supertest');
const { test } = require('node:test');
const { createApp } = require('../src/app');

const jwtSecret = 'test-secret-with-more-than-thirty-two-characters';

function makePool(users = [], menus = [], reservations = []) {
  return {
    users,
    menus,
    reservations,
    legacyUsers: users.map((user) => ({ id: user.id, email: user.email })),
    async query(sql, values = []) {
      if (sql.includes('LOWER(email) = LOWER($1)')) {
        const user = this.users.find((item) => item.email === values[0].toLowerCase());
        return { rows: user ? [{ ...user }] : [], rowCount: user ? 1 : 0 };
      }
      if (sql.includes('INSERT INTO app_users')) {
        if (this.users.some((item) => item.email === values[1])) {
          return { rows: [], rowCount: 0 };
        }
        const user = {
          id: 'student-1',
          nom: values[0],
          email: values[1],
          password_hash: values[2],
          role: 'etudiant',
        };
        this.users.push(user);
        return { rows: [{ id: user.id }], rowCount: 1 };
      }
      if (sql.includes('FROM app_users WHERE id = $1')) {
        const user = this.users.find((item) => item.id === values[0]);
        if (!user) return { rows: [], rowCount: 0 };
        const { id, nom, email, role } = user;
        return { rows: [{ id, nom, email, role }], rowCount: 1 };
      }
      if (sql.includes('AS "totalUsers"')) {
        return {
          rows: [{
            totalUsers: this.users.length,
            totalMenus: this.menus.length,
            availableMenus: this.menus.filter((menu) => menu.disponible).length,
            totalReservations: this.reservations.length,
            confirmedReservations: this.reservations.filter(
              (reservation) => reservation.statut === 'confirmee',
            ).length,
            completedReservations: this.reservations.filter(
              (reservation) => reservation.statut === 'terminee',
            ).length,
            cancelledReservations: this.reservations.filter(
              (reservation) => reservation.statut === 'annulee',
            ).length,
          }],
          rowCount: 1,
        };
      }
      if (sql.includes('FROM utilisateurs') && sql.includes('LOWER(email)')) {
        const user = this.legacyUsers.find(
          (item) => item.email.toLowerCase() === values[0].toLowerCase(),
        );
        return { rows: user ? [{ id: user.id }] : [], rowCount: user ? 1 : 0 };
      }
      if (sql.includes('INSERT INTO utilisateurs')) {
        const appUser = this.users.find((item) => item.id === values[0]);
        if (!appUser) return { rows: [], rowCount: 0 };
        const existingUser = this.legacyUsers.find(
          (item) => item.email === appUser.email,
        );
        if (existingUser) return { rows: [], rowCount: 0 };
        const legacyUser = { id: appUser.id, email: appUser.email };
        this.legacyUsers.push(legacyUser);
        return { rows: [{ id: legacyUser.id }], rowCount: 1 };
      }
      if (sql.includes('FROM restaurants WHERE nom = $1')) {
        const exists = values[0] === 'Resto U Central';
        return {
          rows: exists ? [{ id: '1' }] : [],
          rowCount: exists ? 1 : 0,
        };
      }
      if (sql.includes('FROM reservations r') && sql.includes('app_user_id = $1')) {
        const rows = this.reservations
          .filter((reservation) => reservation.app_user_id === values[0])
          .map(({ id, date, heure, personnes, restaurant_name }) => ({
            id,
            dateTime: `${date}T${heure}:00Z`,
            guestCount: personnes,
            restaurantName: restaurant_name,
          }));
        return { rows, rowCount: rows.length };
      }
      if (sql.includes('INSERT INTO reservations')) {
        const reservation = {
          id: `reservation-${this.reservations.length + 1}`,
          code: values[0],
          utilisateur_id: values[1],
          restaurant_id: values[2],
          date: values[3],
          heure: values[4],
          personnes: values[5],
          statut: 'confirmee',
          app_user_id: values[6],
          restaurant_name: 'Resto U Central',
        };
        this.reservations.push(reservation);
        return {
          rows: [{
            id: reservation.id,
            dateTime: `${reservation.date}T${reservation.heure}:00Z`,
            guestCount: reservation.personnes,
            restaurantName: reservation.restaurant_name,
          }],
          rowCount: 1,
        };
      }
      if (sql.includes('SELECT 1')) return { rows: [{ '?column?': 1 }], rowCount: 1 };
      if (sql.includes('FROM menus')) return { rows: this.menus, rowCount: this.menus.length };
      if (sql.includes('INSERT INTO menus')) {
        this.menus.push({
          id: 'menu-1',
          nom: values[0],
          description: values[1],
          regime: values[2],
          type: values[3],
          date: values[4],
          disponible: values[5],
          image: values[6],
        });
        return { rows: [{ id: 'menu-1' }], rowCount: 1 };
      }
      if (sql.includes('DELETE FROM menus')) {
        const found = this.menus.findIndex((menu) => menu.id === values[0]);
        if (found < 0) return { rows: [], rowCount: 0 };
        const [menu] = this.menus.splice(found, 1);
        return { rows: [{ id: menu.id }], rowCount: 1 };
      }
      throw new Error(`Unexpected SQL in test: ${sql}`);
    },
  };
}

async function makeApp(users = [], menus = [], reservations = []) {
  const pool = makePool(users, menus, reservations);
  const app = createApp({ pool, jwtSecret });
  return { app, pool };
}

test('signup creates a student with a hashed password and login returns a token', async () => {
  const { app, pool } = await makeApp();
  const signup = await request(app).post('/auth/signup').send({
    nom: 'Étudiant',
    email: 'STUDENT@example.com',
    motDePasse: 'secret123',
  });
  assert.equal(signup.status, 201);
  assert.equal(signup.body.id, 'student-1');
  assert.equal(pool.users[0].role, 'etudiant');
  assert.notEqual(pool.users[0].password_hash, 'secret123');
  assert.equal(await bcrypt.compare('secret123', pool.users[0].password_hash), true);

  const login = await request(app).post('/auth/login').send({
    email: 'student@example.com',
    motDePasse: 'secret123',
  });
  assert.equal(login.status, 200);
  assert.equal(login.body.role, 'etudiant');
  assert.equal(typeof login.body.accessToken, 'string');
});

test('login returns a useful unauthorized response for invalid credentials', async () => {
  const passwordHash = await bcrypt.hash('secret123', 4);
  const { app } = await makeApp([{
    id: 'student-1',
    nom: 'Étudiant',
    email: 'student@example.com',
    role: 'etudiant',
    password_hash: passwordHash,
  }]);
  const response = await request(app).post('/auth/login').send({
    email: 'student@example.com',
    motDePasse: 'wrong-password',
  });
  assert.equal(response.status, 401);
  assert.match(response.body.error, /incorrect/i);
});

test('admin menu writes require a valid admin token', async () => {
  const studentHash = await bcrypt.hash('secret123', 4);
  const adminHash = await bcrypt.hash('secret123', 4);
  const { app, pool } = await makeApp([
    {
      id: 'student-1',
      nom: 'Étudiant',
      email: 'student@example.com',
      role: 'etudiant',
      password_hash: studentHash,
    },
    {
      id: 'admin-1',
      nom: 'Admin',
      email: 'admin@example.com',
      role: 'admin',
      password_hash: adminHash,
    },
  ]);
  const menu = {
    nom: 'Riz aux légumes',
    description: 'Un plat végétal.',
    regime: 'Vegan',
    type: 'Menu du jour',
    date: '2026-11-23',
    disponible: true,
    image: null,
  };
  const studentToken = jwt.sign({ sub: 'student-1' }, jwtSecret, {
    expiresIn: '1h',
    issuer: 'smart-restou-api',
    audience: 'smart-restou-app',
  });
  const rejected = await request(app)
    .post('/menus')
    .set('Authorization', `Bearer ${studentToken}`)
    .send(menu);
  assert.equal(rejected.status, 403);
  assert.equal(pool.menus.length, 0);

  const adminToken = jwt.sign({ sub: 'admin-1' }, jwtSecret, {
    expiresIn: '1h',
    issuer: 'smart-restou-api',
    audience: 'smart-restou-app',
  });
  const created = await request(app)
    .post('/menus')
    .set('Authorization', `Bearer ${adminToken}`)
    .send(menu);
  assert.equal(created.status, 201);
  assert.equal(created.body.id, 'menu-1');
});

test('admin statistics are available only to admins', async () => {
  const passwordHash = await bcrypt.hash('secret123', 4);
  const { app } = await makeApp(
    [
      {
        id: 'student-1',
        nom: 'Étudiant',
        email: 'student@example.com',
        role: 'etudiant',
        password_hash: passwordHash,
      },
      {
        id: 'admin-1',
        nom: 'Admin',
        email: 'admin@example.com',
        role: 'admin',
        password_hash: passwordHash,
      },
    ],
    [{ id: 'menu-1', disponible: true }, { id: 'menu-2', disponible: false }],
    [
      { id: 'reservation-1', statut: 'confirmee' },
      { id: 'reservation-2', statut: 'terminee' },
    ],
  );
  const tokenFor = (id) => jwt.sign({ sub: id }, jwtSecret, {
    expiresIn: '1h',
    issuer: 'smart-restou-api',
    audience: 'smart-restou-app',
  });

  const studentResponse = await request(app)
    .get('/admin/statistics')
    .set('Authorization', `Bearer ${tokenFor('student-1')}`);
  assert.equal(studentResponse.status, 403);

  const adminResponse = await request(app)
    .get('/admin/statistics')
    .set('Authorization', `Bearer ${tokenFor('admin-1')}`);
  assert.equal(adminResponse.status, 200);
  assert.deepEqual(adminResponse.body, {
    totalUsers: 2,
    totalMenus: 2,
    availableMenus: 1,
    totalReservations: 2,
    confirmedReservations: 1,
    completedReservations: 1,
    cancelledReservations: 0,
  });
});

test('reservations are stored and only returned to their owner', async () => {
  const studentHash = await bcrypt.hash('secret123', 4);
  const otherHash = await bcrypt.hash('secret123', 4);
  const { app, pool } = await makeApp(
    [
      {
        id: 'student-1',
        nom: 'Étudiant',
        email: 'student@example.com',
        role: 'etudiant',
        password_hash: studentHash,
      },
      {
        id: 'student-2',
        nom: 'Autre étudiant',
        email: 'other@example.com',
        role: 'etudiant',
        password_hash: otherHash,
      },
    ],
    [],
    [{
      id: 'reservation-other',
      app_user_id: 'student-2',
      date: new Date(Date.now() + 2 * 60 * 60 * 1000).toISOString().slice(0, 10),
      heure: '23:00',
      personnes: 2,
      restaurant_name: 'Resto U Central',
    }],
  );
  const token = jwt.sign({ sub: 'student-1' }, jwtSecret, {
    expiresIn: '1h',
    issuer: 'smart-restou-api',
    audience: 'smart-restou-app',
  });
  const dateTime = new Date(Date.now() + 60 * 60 * 1000).toISOString();
  const created = await request(app)
    .post('/reservations')
    .set('Authorization', `Bearer ${token}`)
    .send({
      dateTime,
      guestCount: 3,
      restaurantName: 'Resto U Central',
    });

  assert.equal(created.status, 201);
  assert.equal(
    pool.reservations.find((reservation) => reservation.id === created.body.id)
      .app_user_id,
    'student-1',
  );
  assert.equal(created.body.guestCount, 3);

  const listed = await request(app)
    .get('/reservations')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(listed.status, 200);
  assert.equal(listed.body.length, 1);
  assert.equal(listed.body[0].id, created.body.id);
});

test('reservation creation rejects invalid guest counts and unauthenticated users', async () => {
  const passwordHash = await bcrypt.hash('secret123', 4);
  const { app } = await makeApp([{
    id: 'student-1',
    nom: 'Étudiant',
    email: 'student@example.com',
    role: 'etudiant',
    password_hash: passwordHash,
  }]);
  const unauthenticated = await request(app).get('/reservations');
  assert.equal(unauthenticated.status, 401);

  const token = jwt.sign({ sub: 'student-1' }, jwtSecret, {
    expiresIn: '1h',
    issuer: 'smart-restou-api',
    audience: 'smart-restou-app',
  });
  const response = await request(app)
    .post('/reservations')
    .set('Authorization', `Bearer ${token}`)
    .send({
      dateTime: new Date(Date.now() + 60 * 60 * 1000).toISOString(),
      guestCount: 11,
      restaurantName: 'Resto U Central',
    });
  assert.equal(response.status, 400);
});
