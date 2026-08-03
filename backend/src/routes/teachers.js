const express = require('express');
const { isValidEmail, isValidPhone, requireFields } = require('../validators');

function teachersRoute(store) {
  const router = express.Router();

  router.get('/', (req, res) => {
    const { search = '', department, subject } = req.query;
    const query = String(search).trim().toLowerCase();

    let teachers = [...store.get('teachers')];
    if (query) {
      teachers = teachers.filter(
        (teacher) =>
          teacher.fullName.toLowerCase().includes(query) ||
          teacher.email.toLowerCase().includes(query),
      );
    }
    if (department) {
      teachers = teachers.filter((teacher) => teacher.department === department);
    }
    if (subject) {
      teachers = teachers.filter((teacher) => teacher.subject === subject);
    }

    res.json(teachers);
  });

  router.post('/', (req, res) => {
    const requiredError = requireFields(req.body, [
      'fullName',
      'email',
      'phoneNumber',
      'subject',
      'department',
      'qualification',
      'experience',
      'gender',
      'address',
    ]);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }
    if (!isValidEmail(req.body.email)) {
      return res.status(400).json({ error: 'Invalid email format' });
    }
    if (!isValidPhone(req.body.phoneNumber)) {
      return res.status(400).json({ error: 'Phone number must have exactly 10 digits' });
    }

    const teachers = store.get('teachers');
    const duplicate = teachers.some(
      (teacher) => teacher.email.toLowerCase() === req.body.email.trim().toLowerCase(),
    );
    if (duplicate) {
      return res.status(400).json({ error: 'Email already exists' });
    }

    const teacher = {
      id: store.nextPrefixId(teachers, 'T'),
      fullName: req.body.fullName.trim(),
      email: req.body.email.trim().toLowerCase(),
      phoneNumber: req.body.phoneNumber.trim(),
      subject: req.body.subject.trim(),
      department: req.body.department.trim(),
      qualification: req.body.qualification.trim(),
      experience: req.body.experience.trim(),
      gender: req.body.gender.trim(),
      address: req.body.address.trim(),
    };
    teachers.push(teacher);
    store.save('teachers');
    return res.status(201).json(teacher);
  });

  router.put('/:id', (req, res) => {
    const teachers = store.get('teachers');
    const teacher = teachers.find((item) => item.id === req.params.id);
    if (!teacher) {
      return res.status(404).json({ error: 'Teacher not found' });
    }

    const requiredError = requireFields(req.body, [
      'fullName',
      'email',
      'phoneNumber',
      'subject',
      'department',
      'qualification',
      'experience',
      'gender',
      'address',
    ]);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }
    if (!isValidEmail(req.body.email)) {
      return res.status(400).json({ error: 'Invalid email format' });
    }
    if (!isValidPhone(req.body.phoneNumber)) {
      return res.status(400).json({ error: 'Phone number must have exactly 10 digits' });
    }

    const duplicate = teachers.some(
      (item) =>
        item.id !== teacher.id && item.email.toLowerCase() === req.body.email.trim().toLowerCase(),
    );
    if (duplicate) {
      return res.status(400).json({ error: 'Email already exists' });
    }

    Object.assign(teacher, {
      fullName: req.body.fullName.trim(),
      email: req.body.email.trim().toLowerCase(),
      phoneNumber: req.body.phoneNumber.trim(),
      subject: req.body.subject.trim(),
      department: req.body.department.trim(),
      qualification: req.body.qualification.trim(),
      experience: req.body.experience.trim(),
      gender: req.body.gender.trim(),
      address: req.body.address.trim(),
    });

    store.save('teachers');
    return res.json(teacher);
  });

  router.delete('/:id', (req, res) => {
    const teachers = store.get('teachers');
    const index = teachers.findIndex((item) => item.id === req.params.id);
    if (index === -1) {
      return res.status(404).json({ error: 'Teacher not found' });
    }

    teachers.splice(index, 1);
    store.save('teachers');

    const assignments = store.get('assignments');
    const filteredAssignments = assignments.filter((item) => item.teacherId !== req.params.id);
    if (filteredAssignments.length !== assignments.length) {
      assignments.length = 0;
      assignments.push(...filteredAssignments);
      store.save('assignments');
    }

    return res.json({ message: 'Teacher deleted' });
  });

  return router;
}

module.exports = teachersRoute;
