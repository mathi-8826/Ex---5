const fs = require('fs');
const path = require('path');

const dataDir = path.join(__dirname, '..', 'data');
const files = {
  teachers: 'teachers.json',
  students: 'students.json',
  attendance: 'attendance.json',
  marks: 'marks.json',
  assignments: 'assignments.json',
};

const defaults = {
  teachers: [
    {
      id: 'T001',
      fullName: 'Anitha Rao',
      email: 'anitha.rao@school.com',
      phoneNumber: '9876543210',
      subject: 'Mathematics',
      department: 'Science',
      qualification: 'M.Sc Mathematics',
      experience: '6',
      gender: 'Female',
      address: 'Chennai',
    },
    {
      id: 'T002',
      fullName: 'Karthik Menon',
      email: 'karthik.menon@school.com',
      phoneNumber: '9123456780',
      subject: 'Physics',
      department: 'Science',
      qualification: 'M.Sc Physics',
      experience: '8',
      gender: 'Male',
      address: 'Coimbatore',
    },
  ],
  students: [
    {
      id: 'S001',
      name: 'Aarav',
      rollNumber: 'R101',
      registerNumber: 'REG101',
      department: 'Science',
      year: '2',
      section: 'A',
      gender: 'Male',
      dateOfBirth: '2007-04-16',
      email: 'aarav@student.com',
      phoneNumber: '9000000001',
      parentName: 'Rajesh',
      parentPhone: '9000000101',
      address: 'Madurai',
      teacherId: 'T001',
    },
    {
      id: 'S002',
      name: 'Diya',
      rollNumber: 'R102',
      registerNumber: 'REG102',
      department: 'Science',
      year: '2',
      section: 'A',
      gender: 'Female',
      dateOfBirth: '2007-09-01',
      email: 'diya@student.com',
      phoneNumber: '9000000002',
      parentName: 'Suresh',
      parentPhone: '9000000102',
      address: 'Salem',
      teacherId: 'T002',
    },
  ],
  attendance: [],
  marks: [],
  assignments: [
    {
      id: 1,
      teacherId: 'T001',
      studentIds: ['S001'],
      updatedAt: new Date().toISOString(),
    },
    {
      id: 2,
      teacherId: 'T002',
      studentIds: ['S002'],
      updatedAt: new Date().toISOString(),
    },
  ],
};

const state = {
  teachers: [],
  students: [],
  attendance: [],
  marks: [],
  assignments: [],
};

function ensureDir() {
  if (!fs.existsSync(dataDir)) {
    fs.mkdirSync(dataDir, { recursive: true });
  }
}

function filePath(key) {
  return path.join(dataDir, files[key]);
}

function loadFile(key) {
  const target = filePath(key);
  if (!fs.existsSync(target)) {
    fs.writeFileSync(target, JSON.stringify(defaults[key], null, 2));
    return JSON.parse(JSON.stringify(defaults[key]));
  }

  const raw = fs.readFileSync(target, 'utf-8');
  return JSON.parse(raw);
}

function save(key) {
  fs.writeFileSync(filePath(key), JSON.stringify(state[key], null, 2));
}

function initialize() {
  ensureDir();
  for (const key of Object.keys(state)) {
    state[key] = loadFile(key);
  }
}

function get(key) {
  return state[key];
}

function nextNumericId(items) {
  return items.reduce((maxId, item) => Math.max(maxId, Number(item.id) || 0), 0) + 1;
}

function nextPrefixId(items, prefix) {
  const max = items.reduce((current, item) => {
    if (typeof item.id !== 'string' || !item.id.startsWith(prefix)) {
      return current;
    }
    const numeric = Number.parseInt(item.id.substring(prefix.length), 10);
    return Number.isNaN(numeric) ? current : Math.max(current, numeric);
  }, 0);
  return `${prefix}${String(max + 1).padStart(3, '0')}`;
}

function isStudentAssignedToTeacher(teacherId, studentId) {
  return state.assignments.some(
    (assignment) =>
      assignment.teacherId === teacherId &&
      Array.isArray(assignment.studentIds) &&
      assignment.studentIds.includes(studentId),
  );
}

module.exports = {
  initialize,
  get,
  save,
  nextNumericId,
  nextPrefixId,
  isStudentAssignedToTeacher,
};
