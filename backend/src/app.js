const express = require('express');
const cors = require('cors');

const dataStore = require('./dataStore');
const teachersRoute = require('./routes/teachers');
const studentsRoute = require('./routes/students');
const attendanceRoute = require('./routes/attendance');
const marksRoute = require('./routes/marks');
const assignmentsRoute = require('./routes/assignments');

const app = express();

app.use(cors());
app.use(express.json());

const store = {
  initialize: dataStore.initialize,
  get: dataStore.get,
  save: dataStore.save,
  nextNumericId: dataStore.nextNumericId,
  nextPrefixId: dataStore.nextPrefixId,
  isStudentAssignedToTeacher: dataStore.isStudentAssignedToTeacher,
};

app.get('/', (req, res) => {
  res.json({ message: 'Student Management API running' });
});

app.use('/teachers', teachersRoute(store));
app.use('/students', studentsRoute(store));
app.use('/attendance', attendanceRoute(store));
app.use('/marks', marksRoute(store));
app.use('/assignments', assignmentsRoute(store));

module.exports = { app, store };
