db = db.getSiblingDB('users');
db.users.createIndex({ username: 1 }, { unique: true });
db.users.createIndex({ email: 1 }, { unique: true });
db.users.updateOne(
  { username: 'admin' },
  {
    $setOnInsert: {
      username: 'admin',
      email: 'admin@roboshop.com',
      password: '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy',
      firstName: 'Admin',
      lastName: 'User',
      phone: '555-0100',
      createdAt: new Date()
    }
  },
  { upsert: true }
);
