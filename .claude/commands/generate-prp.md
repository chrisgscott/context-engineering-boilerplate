# Command: generate-prp

Generate a comprehensive Product Requirements Prompt (PRP) from an INITIAL.md file.

## Usage
`/generate-prp $ARGUMENTS`

Where $ARGUMENTS is the path to the INITIAL.md file (default: INITIAL.md)

## Steps:

1. **Read the INITIAL.md file**
   - Parse FEATURE, EXAMPLES, DOCUMENTATION, and OTHER sections
   - Extract key requirements and constraints

2. **Analyze Codebase Context**
   - Search for similar implementations
   - Identify patterns to follow
   - Find relevant test examples

3. **Generate Comprehensive PRP**
   - Create detailed functional requirements
   - Define non-functional requirements
   - Build step-by-step implementation plan
   - Include validation gates

4. **Structure the PRP**
   - Executive summary
   - Detailed requirements
   - Implementation phases
   - Code examples from codebase
   - Testing strategy
   - Validation gates
   - Success metrics

5. **Add Context-Specific Details**
   - Pull in actual code patterns from the repository
   - Reference specific files and line numbers
   - Include exact API formats used in the project
   - Match testing patterns from existing tests

6. **Include Validation Requirements**
   - Specify all tests that must pass
   - Define performance benchmarks
   - Set code coverage requirements
   - List documentation updates needed

7. **Save the PRP**
   - Create file in PRPs/ directory
   - Name based on feature: `PRPs/[feature-name].md`
   - Include execution instructions for Claude Code

## Important Notes:
- **IMPORTANT:** The PRP must be completely self-contained
- Include actual code examples, not placeholders
- Reference specific files that should be followed
- Be explicit about validation gates - no task is complete until all tests pass
- **Proactively** identify edge cases and include handling requirements