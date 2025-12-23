import nx from '@nx/eslint-plugin';
import importPlugin from 'eslint-plugin-import';

export default [
  ...nx.configs['flat/base'],
  ...nx.configs['flat/typescript'],
  ...nx.configs['flat/javascript'],
  {
    ignores: ['**/dist', '**/out-tsc', 'node_modules', 'pnpm-lock.yaml', '.nx'],
  },
  {
    files: ['**/*.ts', '**/*.tsx', '**/*.js', '**/*.jsx'],
    rules: {
      '@nx/enforce-module-boundaries': [
        'error',
        {
          enforceBuildableLibDependency: true,
          allow: ['^.*/eslint(\\.base)?\\.config\\.[cm]?[jt]s$'],
          depConstraints: [
            // Domain (core + features) is the innermost layer
            {
              sourceTag: 'layer:domain',
              onlyDependOnLibsWithTags: ['layer:domain'],
            },
            // Application use-cases can depend on domain and other application libs
            {
              sourceTag: 'layer:application',
              onlyDependOnLibsWithTags: ['layer:domain', 'layer:application'],
            },
            // Data layer (ORM, repositories) can depend on domain + infra + itself
            {
              sourceTag: 'layer:data',
              onlyDependOnLibsWithTags: ['layer:data', 'layer:domain'],
            },
            // Infra (cross-cutting technical concerns) can depend on domain + application + itself
            {
              sourceTag: 'layer:infra',
              onlyDependOnLibsWithTags: ['layer:infra', 'layer:domain', 'layer:application'],
            },
            // Presentation (controllers, DTOs, modules) must NOT depend directly on data/infra
            {
              sourceTag: 'layer:presentation',
              onlyDependOnLibsWithTags: ['layer:presentation', 'layer:application', 'layer:domain'],
            },
            // App shell (api-gateway) is the outermost layer, allowed to depend on everything
            {
              sourceTag: 'layer:app',
              onlyDependOnLibsWithTags: [
                'layer:di',
                'layer:application',
                'layer:data',
                'layer:infra',
                'layer:presentation',
              ],
            },
            // Module injection (DI) layer can depend on all layers
            {
              sourceTag: 'layer:di',
              onlyDependOnLibsWithTags: [
                'layer:di',
                'layer:domain',
                'layer:application',
                'layer:data',
                'layer:infra',
                'layer:presentation',
              ],
            },
          ],
        },
      ],
    },
  },
  {
    files: ['**/*.ts', '**/*.js'],
    plugins: {
      import: importPlugin,
    },
    // Only use the node resolver; we don't need the TS resolver for import/order
    // and it causes "typescript with invalid interface loaded as resolver" with flat config.
    settings: {
      'import/resolver': {
        node: true,
      },
    },
    rules: {
      // Keep Clean Architecture rule from the block above; don't redefine it here.
      'sort-imports': [
        'error',
        {
          ignoreCase: true,
          ignoreDeclarationSort: true,
          ignoreMemberSort: false,
        },
      ],
      'import/order': [
        'error',
        {
          warnOnUnassignedImports: true,
          groups: [
            'builtin',
            'external',
            'internal',
            'parent',
            'sibling',
            'index',
            'object',
            'type',
          ],
          pathGroups: [
            {
              pattern: '@nestjs/**',
              group: 'external',
              position: 'before',
            },
            {
              pattern: '@auth/**',
              group: 'internal',
              position: 'before',
            },
            {
              pattern: '@core/**',
              group: 'internal',
              position: 'before',
            },
            {
              pattern: '@user/**',
              group: 'internal',
              position: 'before',
            },
            {
              pattern: '../**',
              group: 'sibling',
              position: 'after',
            },
            {
              pattern: './**',
              group: 'sibling',
              position: 'before',
            },
          ],
          pathGroupsExcludedImportTypes: ['builtin'],
          distinctGroup: false,
          'newlines-between': 'always',
          alphabetize: {
            order: 'asc',
            caseInsensitive: true,
          },
        },
      ],
      'import/first': 'error',
      'import/newline-after-import': 'error',
      'import/no-duplicates': 'error',
      'no-multiple-empty-lines': ['error', { max: 1, maxEOF: 0, maxBOF: 0 }],
    },
  },
  {
    files: [
      '**/*.ts',
      '**/*.tsx',
      '**/*.cts',
      '**/*.mts',
      '**/*.js',
      '**/*.jsx',
      '**/*.cjs',
      '**/*.mjs',
    ],
    // Override or add rules here
    rules: {},
  },
];
