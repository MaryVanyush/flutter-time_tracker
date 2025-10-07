const express = require('express');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

let users = [
  {
    id: 'user-1',
    email: 'test@user.com',
    password: 'test1234',
    name: 'Test User',
  }
];

let shifts = [];
let currentToken = null;

const generateToken = () => {
  return 'mock-token-' + Date.now();
};

const findUserByEmail = (email) => {
  return users.find(user => user.email === email);
};

const findUserById = (id) => {
  return users.find(user => user.id === id);
};

const findShiftById = (id) => {
  return shifts.find(shift => shift.id === id);
};

const getUserShifts = (userId) => {
  return shifts.filter(shift => shift.userId === userId);
};

const getActiveShift = (userId) => {
  return shifts.find(shift => 
    shift.userId === userId && shift.status === 'active'
  );
};

app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({
      error: 'Email and password are required'
    });
  }

  const user = findUserByEmail(email);
  
  if (!user || user.password !== password) {
    return res.status(401).json({
      error: 'Invalid email or password'
    });
  }

  const token = generateToken();
  currentToken = token;

  res.json({
    user: {
      id: user.id,
      email: user.email,
      name: user.name,
    },
    token: token,
  });
});

app.post('/api/auth/register', (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({
      error: 'Email and password are required'
    });
  }

  if (password.length < 6) {
    return res.status(400).json({
      error: 'Password must be at least 6 characters'
    });
  }

  const existingUser = findUserByEmail(email);
  if (existingUser) {
    return res.status(409).json({
      error: 'User with this email already exists'
    });
  }

  const newUser = {
    id: uuidv4(),
    email: email,
    password: password,
    name: email.split('@')[0],
  };

  users.push(newUser);

  const token = generateToken();
  currentToken = token;

  res.status(201).json({
    user: {
      id: newUser.id,
      email: newUser.email,
      name: newUser.name,
    },
    token: token,
  });
});

app.post('/api/shifts/start', (req, res) => {
  const { userId } = req.body;

  if (!userId) {
    return res.status(400).json({
      error: 'User ID is required'
    });
  }

  const user = findUserById(userId);
  if (!user) {
    return res.status(404).json({
      error: 'User not found'
    });
  }

  const activeShift = getActiveShift(userId);
  if (activeShift) {
    return res.status(400).json({
      error: 'User already has an active shift'
    });
  }

  const newShift = {
    id: uuidv4(),
    userId: userId,
    startTime: new Date().toISOString(),
    endTime: null,
    status: 'active',
    report: null,
  };

  shifts.push(newShift);

  res.status(201).json(newShift);
});

app.patch('/api/shifts/finish', (req, res) => {
  const { shiftId, report } = req.body;

  if (!shiftId) {
    return res.status(400).json({
      error: 'Shift ID is required'
    });
  }

  const shift = findShiftById(shiftId);
  if (!shift) {
    return res.status(404).json({
      error: 'Shift not found'
    });
  }

  if (shift.status !== 'active') {
    return res.status(400).json({
      error: 'Shift is not active'
    });
  }

  shift.endTime = new Date().toISOString();
  shift.status = 'finished';
  shift.report = report || null;

  res.json(shift);
});

app.get('/api/shifts', (req, res) => {
  const { userId } = req.query;

  if (!userId) {
    return res.status(400).json({
      error: 'User ID is required'
    });
  }

  const userShifts = getUserShifts(userId);
  res.json(userShifts);
});

app.get('/api/shifts/active', (req, res) => {
  const { userId } = req.query;

  if (!userId) {
    return res.status(400).json({
      error: 'User ID is required'
    });
  }

  const activeShift = getActiveShift(userId);
  if (!activeShift) {
    return res.status(404).json({
      error: 'No active shift found'
    });
  }

  res.json(activeShift);
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    error: 'Something went wrong!'
  });
});

app.use('*', (req, res) => {
  res.status(404).json({
    error: 'Route not found'
  });
});

app.listen(PORT, () => {
  console.log(`🚀 Mock API server running on http://localhost:${PORT}`);
  console.log(`📊 Health check: http://localhost:${PORT}/api/health`);
  console.log(`👤 Test user: test@user.com / test1234`);
});
