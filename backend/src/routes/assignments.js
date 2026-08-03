const express = require('express');

function assignmentsRoute(store) {
  const router = express.Router();

  router.get('/', (req, res) => {
    const { teacherId } = req.query;
    const assignments = store.get('assignments');
    if (teacherId) {
      return res.json(assignments.filter((item) => item.teacherId === teacherId));
    }
    return res.json(assignments);
  });

  router.post('/', (req, res) => {
    const { teacherId, studentIds } = req.body;
    if (typeof teacherId !== 'string' || !teacherId.trim()) {
      return res.status(400).json({ error: 'teacherId is required' });
    }
    if (!Array.isArray(studentIds)) {
      return res.status(400).json({ error: 'studentIds must be an array' });
    }

    const teachers = store.get('teachers');
    const students = store.get('students');
    const teacherExists = teachers.some((teacher) => teacher.id === teacherId);
    if (!teacherExists) {
      return res.status(400).json({ error: 'Teacher not found' });
    }
    const invalidStudentId = studentIds.find((id) => !students.some((student) => student.id === id));
    if (invalidStudentId) {
      return res.status(400).json({ error: `Student ${invalidStudentId} not found` });
    }

    const assignments = store.get('assignments');
    let assignment = assignments.find((item) => item.teacherId === teacherId);
    if (!assignment) {
      assignment = {
        id: store.nextNumericId(assignments),
        teacherId,
        studentIds: [],
        updatedAt: new Date().toISOString(),
      };
      assignments.push(assignment);
    }

    assignment.studentIds = [...new Set(studentIds)];
    assignment.updatedAt = new Date().toISOString();
    store.save('assignments');
    return res.json(assignment);
  });

  router.delete('/:id', (req, res) => {
    const id = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(id)) {
      return res.status(400).json({ error: 'Invalid assignment id' });
    }

    const assignments = store.get('assignments');
    const index = assignments.findIndex((item) => item.id === id);
    if (index === -1) {
      return res.status(404).json({ error: 'Assignment not found' });
    }
    assignments.splice(index, 1);
    store.save('assignments');
    return res.json({ message: 'Assignment deleted' });
  });

  return router;
}

module.exports = assignmentsRoute;
