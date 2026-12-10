import { createOpenAPI } from 'fumadocs-openapi/server';

// The panel OpenAPI spec is committed at public/openapi.json (synced from
// frontend/public/openapi.json).
export const openapi = createOpenAPI({
  input: ['./public/openapi.json'],
});
