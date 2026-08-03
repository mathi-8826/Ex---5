class GradeUtils {
  static double percentage({
    required double marksObtained,
    required double maximumMarks,
  }) {
    if (maximumMarks <= 0) {
      return 0;
    }
    return (marksObtained / maximumMarks) * 100;
  }

  static String gradeFromPercentage(double percent) {
    if (percent >= 90) return 'A+';
    if (percent >= 80) return 'A';
    if (percent >= 70) return 'B+';
    if (percent >= 60) return 'B';
    if (percent >= 50) return 'C';
    return 'Fail';
  }
}
