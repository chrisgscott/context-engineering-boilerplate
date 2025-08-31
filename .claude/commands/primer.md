# Command: primer

Perform comprehensive repository analysis to understand the codebase structure, patterns, and conventions.

## Usage
`/primer`

## Steps:

1. **Project Structure Analysis**
   - Identify project type (Python, Node, Go, etc.)
   - Map directory structure
   - Locate key configuration files
   - Find test directories

2. **Dependency Analysis**
   - Read package.json/requirements.txt/go.mod
   - List key dependencies and versions
   - Identify testing frameworks
   - Note build tools

3. **Code Pattern Discovery**
   - Analyze 5-10 key files
   - Identify naming conventions
   - Document import patterns
   - Find error handling patterns
   - Note commenting style

4. **API Pattern Analysis** (if applicable)
   - Find API route definitions
   - Document request/response formats
   - Identify authentication methods
   - Note middleware usage

5. **Database Pattern Analysis** (if applicable)
   - Find model/schema definitions
   - Document query patterns
   - Identify ORM/database library
   - Note migration approach

6. **Testing Pattern Analysis**
   - Examine test file structure
   - Document test naming conventions
   - Identify assertion patterns
   - Note mocking strategies

7. **Documentation Review**
   - Read README.md
   - Check for API documentation
   - Look for contribution guidelines
   - Find coding standards docs

8. **Generate Summary Report**
   Create a comprehensive report including:
   - Project overview
   - Technology stack
   - Key patterns to follow
   - Testing approach
   - Documentation standards
   - Important files to reference

## Output Format:
```markdown
# Repository Analysis Report

## Project Overview
- **Name:** [project name]
- **Type:** [Web API, CLI tool, Library, etc.]
- **Language:** [primary language]
- **Framework:** [if applicable]

## Technology Stack
- **Runtime:** [Node.js 18, Python 3.11, etc.]
- **Testing:** [Jest, Pytest, etc.]
- **Database:** [PostgreSQL, MongoDB, etc.]
- **Key Libraries:** [list top 5]

## Code Patterns
- **File Naming:** [camelCase, snake_case, etc.]
- **Export Style:** [named, default, etc.]
- **Error Handling:** [try-catch, Result type, etc.]
- **Async Pattern:** [promises, async/await, etc.]

## Key Files to Study
- `[file1]` - Main application entry
- `[file2]` - Core business logic
- `[file3]` - API route definitions
- `[file4]` - Database models
- `[file5]` - Test examples

## Testing Approach
- **Framework:** [testing framework]
- **Structure:** [describe/it, test functions, etc.]
- **Coverage Target:** [if found]
- **Run Command:** `[test command]`

## Next Steps
1. Study the key files listed above
2. Follow established patterns exactly
3. Use existing test examples as templates
4. Maintain consistency with current code
```

## Important:
- **Proactively** identify anti-patterns to avoid
- Note any unusual conventions that must be followed
- This analysis informs all future development in this repository