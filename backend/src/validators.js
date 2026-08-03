const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const phonePattern = /^\d{10}$/;

function isNonEmptyString(value) {
  return typeof value === 'string' && value.trim() !== '';
}

function isValidEmail(value) {
  return isNonEmptyString(value) && emailPattern.test(value.trim());
}

function isValidPhone(value) {
  return isNonEmptyString(value) && phonePattern.test(value.trim());
}

function requireFields(payload, fields) {
  for (const field of fields) {
    const value = payload[field];
    if (value === undefined || value === null) {
      return `${field} is required`;
    }
    if (typeof value === 'string' && value.trim() === '') {
      return `${field} is required`;
    }
  }
  return null;
}

function parsePositiveNumber(value) {
  const numeric = Number(value);
  if (!Number.isFinite(numeric) || numeric <= 0) {
    return null;
  }
  return numeric;
}

module.exports = {
  isNonEmptyString,
  isValidEmail,
  isValidPhone,
  requireFields,
  parsePositiveNumber,
};
