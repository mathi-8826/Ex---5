const express = require('express');
const { parsePositiveNumber, requireFields } = require('../validators');

function calculateGrade(percentage) {
  if (percentage >= 90) return 'A+';
  if (percentage >= 80) return 'A';
  if (percentage >= 70) return 'B+';
  if (percentage >= 60) return 'B';
  if (percentage >= 50) return 'C';
  return 'Fail';
}

function marksRoute(store) {
  const router = express.Router();

  router.get('/', (req, res) => {
    const { teacherId, studentId, subject, search = '' } = req.query;
    const query = String(search).trim().toLowerCase();
    const students = store.get('students');

    let marks = [...store.get('marks')];
    if (teacherId) {
      marks = marks.filter((item) => item.teacherId === teacherId);
    }
    if (studentId) {
      marks = marks.filter((item) => item.studentId === studentId);
    }
    if (subject) {
      marks = marks.filter((item) => item.subject === subject);
    }

    const enriched = marks.map((item) => {
      const student = students.find((studentItem) => studentItem.id === item.studentId);
      return {
        ...item,
        studentName: student ? student.name : 'Unknown Student',
      };
    });
    if (query) {
      return res.json(
        enriched.filter(
          (item) =>
            item.studentName.toLowerCase().includes(query) ||
            item.subject.toLowerCase().includes(query) ||
            item.testName.toLowerCase().includes(query),
        ),
      );
    }

    return res.json(enriched);
  });

  router.post('/', (req, res) => {
    const requiredError = requireFields(req.body, [
      'studentId',
      'teacherId',
      'subject',
      'testName',
      'marksObtained',
      'maximumMarks',
    ]);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }

    const marksObtained = parsePositiveNumber(req.body.marksObtained);
    const maximumMarks = parsePositiveNumber(req.body.maximumMarks);
    if (marksObtained === null || maximumMarks === null || marksObtained > maximumMarks) {
      return res.status(400).json({ error: 'Invalid marks values' });
    }
    if (!store.isStudentAssignedToTeacher(req.body.teacherId, req.body.studentId)) {
      return res.status(400).json({ error: 'Student is not assigned to this teacher' });
    }

    const percentage = (marksObtained / maximumMarks) * 100;
    const markRecord = {
      id: store.nextNumericId(store.get('marks')),
      studentId: req.body.studentId,
      teacherId: req.body.teacherId,
      subject: req.body.subject.trim(),
      testName: req.body.testName.trim(),
      marksObtained,
      maximumMarks,
      percentage: Number(percentage.toFixed(2)),
      grade: calculateGrade(percentage),
      remarks: typeof req.body.remarks === 'string' ? req.body.remarks.trim() : '',
      createdAt: new Date().toISOString(),
    };
    store.get('marks').push(markRecord);
    store.save('marks');
    return res.status(201).json(markRecord);
  });

  router.put('/:id', (req, res) => {
    const id = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(id)) {
      return res.status(400).json({ error: 'Invalid marks id' });
    }

    const markRecord = store.get('marks').find((item) => item.id === id);
    if (!markRecord) {
      return res.status(404).json({ error: 'Marks record not found' });
    }

    const requiredError = requireFields(req.body, [
      'studentId',
      'teacherId',
      'subject',
      'testName',
      'marksObtained',
      'maximumMarks',
    ]);
    if (requiredError) {
      return res.status(400).json({ error: requiredError });
    }

    const marksObtained = parsePositiveNumber(req.body.marksObtained);
    const maximumMarks = parsePositiveNumber(req.body.maximumMarks);
    if (marksObtained === null || maximumMarks === null || marksObtained > maximumMarks) {
      return res.status(400).json({ error: 'Invalid marks values' });
    }

    const percentage = (marksObtained / maximumMarks) * 100;
    Object.assign(markRecord, {
      studentId: req.body.studentId,
      teacherId: req.body.teacherId,
      subject: req.body.subject.trim(),
      testName: req.body.testName.trim(),
      marksObtained,
      maximumMarks,
      percentage: Number(percentage.toFixed(2)),
      grade: calculateGrade(percentage),
      remarks: typeof req.body.remarks === 'string' ? req.body.remarks.trim() : '',
    });
    store.save('marks');
    return res.json(markRecord);
  });

  router.delete('/:id', (req, res) => {
    const id = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(id)) {
      return res.status(400).json({ error: 'Invalid marks id' });
    }
    const marks = store.get('marks');
    const index = marks.findIndex((item) => item.id === id);
    if (index === -1) {
      return res.status(404).json({ error: 'Marks record not found' });
    }
    marks.splice(index, 1);
    store.save('marks');
    return res.json({ message: 'Marks record deleted' });
  });

  return router;
}

module.exports = marksRoute;
