# Student Management System (Flutter + Node.js)

Complete role-based Student Management System with:
- Flutter frontend (Material 3 + Provider + HTTP)
- Node.js Express backend
- JSON file persistence (no MongoDB / SQL)

## Features

### Roles
- Admin
- Teacher

### Admin
- Dashboard cards + chart
- Teacher CRUD with validation
- Assign students to teacher (multi-select)
- View assigned students under each teacher

### Teacher
- Dashboard stats:
  - Assigned student count
  - Today's attendance
  - Attendance percentage
  - Average / highest / lowest marks
  - Recent activities
- Student CRUD
- Attendance CRUD + summary
- Marks CRUD with auto percentage and grade

### UX
- Navigation Drawer
- Responsive card/table layouts
- Search
- Filters (department/year/section/subject)
- Sorting
- Pagination
- Form validation
- Snackbars
- Loading indicators
- Confirmation dialogs
- Pull to refresh
- Empty states

## Project structure

```text
lib/
├── models/
├── providers/
├── screens/
├── services/
├── utils/
├── widgets/
└── main.dart
```

## Backend APIs

### Teachers
- `GET /teachers`
- `POST /teachers`
- `PUT /teachers/:id`
- `DELETE /teachers/:id`

### Students
- `GET /students`
- `POST /students`
- `PUT /students/:id`
- `DELETE /students/:id`

### Attendance
- `GET /attendance`
- `POST /attendance`
- `PUT /attendance/:id`
- `DELETE /attendance/:id`

### Marks
- `GET /marks`
- `POST /marks`
- `PUT /marks/:id`
- `DELETE /marks/:id`

### Assignments
- `GET /assignments`
- `POST /assignments`
- `DELETE /assignments/:id`

## Run backend

```bash
cd backend
npm install
npm start
```

Runs on: `http://localhost:3000`

## Run Flutter app

```bash
flutter pub get
flutter run
```

## Data storage

JSON files are stored in:

```text
backend/data/
```

This includes teachers, students, attendance, marks, and assignments.
