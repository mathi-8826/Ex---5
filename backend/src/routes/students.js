const express = require('express');
const { isValidEmail, isValidPhone, requireFields } = require('../validators');

function studentsRoute(store) {
  const router = express.Router();

  router.get('/', (req, res) => {
    const { search = '', department, year, section, teacherId } = req.query;
    const query = String(search).trim().toLowerCase();

    let students = [...store.get('students')];
    if (teacherId) {
      students = students.filter((student) => store.isStudentAssignedToTeacher(teacherId, student.id));
    }
    if (department) {
      students = students.filter((student) => student.department === department);
    }
    if (year) {
      students = students.filter((student) => student.year === String(year));
    }
    if (section) {
      students = students.filter((student) => student.section === section);
    }
    if (query) {
      students = students.filter(
        (student) =>
          student.name.toLowerCase().includes(query) ||
          student.rollNumber.toLowerCase().includes(query) ||
          student.registerNumber.toLowerCase().includes(query),
      );
    }

    res.json(students);
  });

  router.post('/', (req, res) => {
    const requiredError = requireFields(req.body, [
      'name',
      'rollNumber',
      'registerNumber',
      'department',
      'year',
      'section',
      'gender',
      'dateOfBirth',
      'email',
      'phoneNumber',
      'parentName',
      'parentPhone',
      'address',
      'teacherId',
    ]);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }
    if (!isValidEmail(req.body.email)) {
      return res.status(400).json({ error: 'Invalid email format' });
    }
    if (!isValidPhone(req.body.phoneNumber) || !isValidPhone(req.body.parentPhone)) {
      return res.status(400).json({ error: 'Phone numbers must have exactly 10 digits' });
    }

    const teachers = store.get('teachers');
    const teacherExists = teachers.some((teacher) => teacher.id === req.body.teacherId);
    if (!teacherExists) {
      return res.status(400).json({ error: 'Teacher not found' });
    }

    const students = store.get('students');
    const duplicateRoll = students.some(
      (student) => student.rollNumber.toLowerCase() === req.body.rollNumber.trim().toLowerCase(),
    );
    if (duplicateRoll) {
      return res.status(400).json({ error: 'Duplicate roll number not allowed' });
    }

    const student = {
      id: store.nextPrefixId(students, 'S'),
      name: req.body.name.trim(),
      rollNumber: req.body.rollNumber.trim(),
      registerNumber: req.body.registerNumber.trim(),
      department: req.body.department.trim(),
      year: String(req.body.year).trim(),
      section: req.body.section.trim(),
      gender: req.body.gender.trim(),
      dateOfBirth: req.body.dateOfBirth.trim(),
      email: req.body.email.trim().toLowerCase(),
      phoneNumber: req.body.phoneNumber.trim(),
      parentName: req.body.parentName.trim(),
      parentPhone: req.body.parentPhone.trim(),
      address: req.body.address.trim(),
      teacherId: req.body.teacherId.trim(),
    };
    students.push(student);
    store.save('students');

    const assignments = store.get('assignments');
    let assignment = assignments.find((item) => item.teacherId === student.teacherId);
    if (!assignment) {
      assignment = {
        id: store.nextNumericId(assignments),
        teacherId: student.teacherId,
        studentIds: [],
        updatedAt: new Date().toISOString(),
      };
      assignments.push(assignment);
    }
    if (!assignment.studentIds.includes(student.id)) {
      assignment.studentIds.push(student.id);
      assignment.updatedAt = new Date().toISOString();
      store.save('assignments');
    }

    return res.status(201).json(student);
  });

  router.put('/:id', (req, res) => {
    const students = store.get('students');
    const student = students.find((item) => item.id === req.params.id);
    if (!student) {
      return res.status(404).json({ error: 'Student not found' });
    }

    const requiredError = requireFields(req.body, [
      'name',
      'rollNumber',
      'registerNumber',
      'department',
      'year',
      'section',
      'gender',
      'dateOfBirth',
      'email',
      'phoneNumber',
      'parentName',
      'parentPhone',
      'address',
      'teacherId',
    ]);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }

    if (!isValidEmail(req.body.email)) {
      return res.status(400).json({ error: 'Invalid email format' });
    }
    if (!isValidPhone(req.body.phoneNumber) || !isValidPhone(req.body.parentPhone)) {
      return res.status(400).json({ error: 'Phone numbers must have exactly 10 digits' });
    }

    const duplicateRoll = students.some(
      (item) =>
        item.id !== student.id && item.rollNumber.toLowerCase() === req.body.rollNumber.trim().toLowerCase(),
    );
    if (duplicateRoll) {
      return res.status(400).json({ error: 'Duplicate roll number not allowed' });
    }

    Object.assign(student, {
      name: req.body.name.trim(),
      rollNumber: req.body.rollNumber.trim(),
      registerNumber: req.body.registerNumber.trim(),
      department: req.body.department.trim(),
      year: String(req.body.year).trim(),
      section: req.body.section.trim(),
      gender: req.body.gender.trim(),
      dateOfBirth: req.body.dateOfBirth.trim(),
      email: req.body.email.trim().toLowerCase(),
      phoneNumber: req.body.phoneNumber.trim(),
      parentName: req.body.parentName.trim(),
      parentPhone: req.body.parentPhone.trim(),
      address: req.body.address.trim(),
      teacherId: req.body.teacherId.trim(),
    });
    store.save('students');
    return res.json(student);
  });

  router.delete('/:id', (req, res) => {
    const students = store.get('students');
    const studentIndex = students.findIndex((item) => item.id === req.params.id);
    if (studentIndex === -1) {
      return res.status(404).json({ error: 'Student not found' });
    }
    students.splice(studentIndex, 1);
    store.save('students');

    const assignments = store.get('assignments');
    assignments.forEach((assignment) => {
      assignment.studentIds = assignment.studentIds.filter((id) => id !== req.params.id);
    });
    store.save('assignments');

    const attendance = store.get('attendance').filter((item) => item.studentId !== req.params.id);
    store.get('attendance').length = 0;
    store.get('attendance').push(...attendance);
    store.save('attendance');

    const marks = store.get('marks').filter((item) => item.studentId !== req.params.id);
    store.get('marks').length = 0;
    store.get('marks').push(...marks);
    store.save('marks');

    return res.json({ message: 'Student deleted' });
  });

  return router;
}

module.exports = studentsRoute;
