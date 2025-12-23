import backendConfig from './backend/eslint.config.mjs';

// Root ESLint flat config for the whole Mashup repo.
// For now we just reuse the backend Clean Architecture rules.
// Later you can add ios/android specific entries here if needed.
export default [...backendConfig];