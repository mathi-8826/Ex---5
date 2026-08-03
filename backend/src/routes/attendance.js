const express = require('express');
const { requireFields } = require('../validators');

const validStatuses = new Set(['Present', 'Absent', 'Late']);

function attendanceRoute(store) {
  const router = express.Router();

  router.get('/', (req, res) => {
    const { teacherId, studentId, date, status, search = '' } = req.query;
    const query = String(search).trim().toLowerCase();
    const students = store.get('students');

    let records = [...store.get('attendance')];
    if (teacherId) {
      records = records.filter((record) => record.teacherId === teacherId);
    }
    if (studentId) {
      records = records.filter((record) => record.studentId === studentId);
    }
    if (date) {
      records = records.filter((record) => record.date === date);
    }
    if (status) {
      records = records.filter((record) => record.status === status);
    }

    const enriched = records.map((record) => {
      const student = students.find((item) => item.id === record.studentId);
      return {
        ...record,
        studentName: student ? student.name : 'Unknown Student',
      };
    });

    if (query) {
      return res.json(
        enriched.filter(
          (record) =>
            record.studentName.toLowerCase().includes(query) ||
            record.status.toLowerCase().includes(query),
        ),
      );
    }

    return res.json(enriched);
  });

  router.post('/', (req, res) => {
    const requiredError = requireFields(req.body, ['date', 'studentId', 'teacherId', 'status']);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }

    if (!validStatuses.has(req.body.status)) {
      return res.status(400).json({ error: 'Invalid attendance status' });
    }
    const studentExists = store.get('students').some((item) => item.id === req.body.studentId);
    if (!studentExists) {
      return res.status(400).json({ error: 'Student not found' });
    }
    if (!store.isStudentAssignedToTeacher(req.body.teacherId, req.body.studentId)) {
      return res.status(400).json({ error: 'Student is not assigned to this teacher' });
    }

    const attendance = store.get('attendance');
    const duplicate = attendance.some(
      (record) =>
        record.date === req.body.date &&
        record.studentId === req.body.studentId &&
        record.teacherId === req.body.teacherId,
    );
    if (duplicate) {
      return res.status(400).json({ error: 'Attendance already marked for this student and date' });
    }

    const record = {
      id: store.nextNumericId(attendance),
      date: req.body.date,
      studentId: req.body.studentId,
      teacherId: req.body.teacherId,
      status: req.body.status,
      createdAt: new Date().toISOString(),
    };
    attendance.push(record);
    store.save('attendance');
    return res.status(201).json(record);
  });

  router.put('/:id', (req, res) => {
    const id = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(id)) {
      return res.status(400).json({ error: 'Invalid attendance id' });
    }

    const attendance = store.get('attendance');
    const record = attendance.find((item) => item.id === id);
    if (!record) {
      return res.status(404).json({ error: 'Attendance not found' });
    }

    const requiredError = requireFields(req.body, ['date', 'studentId', 'teacherId', 'status']);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }
    if (!validStatuses.has(req.body.status)) {
      return res.status(400).json({ error: 'Invalid attendance status' });
    }
    if (!store.isStudentAssignedToTeacher(req.body.teacherId, req.body.studentId)) {
      return res.status(400).json({ error: 'Student is not assigned to this teacher' });
    }

    Object.assign(record, {
      date: req.body.date,
      studentId: req.body.studentId,
      teacherId: req.body.teacherId,
      status: req.body.status,
    });
    store.save('attendance');
    return res.json(record);
  });

  router.delete('/:id', (req, res) => {
    const id = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(id)) {
      return res.status(400).json({ error: 'Invalid attendance id' });
    }

    const attendance = store.get('attendance');
    const index = attendance.findIndex((item) => item.id === id);
    if (index === -1) {
      return res.status(404).json({ error: 'Attendance not found' });
    }
    attendance.splice(index, 1);
    store.save('attendance');
    return res.json({ message: 'Attendance deleted' });
  });

  return router;
}

module.exports = attendanceRoute;
