# Command: execute-prp

Execute a Product Requirements Prompt to implement a feature end-to-end.

## Usage
`/execute-prp $ARGUMENTS`

Where $ARGUMENTS is the path to the PRP file (e.g., PRPs/user-auth.md)

## Steps:

1. **Read and Validate PRP**
   - Load the specified PRP file
   - Verify all required sections are present
   - Identify implementation phases

2. **Phase 1: Core Implementation**
   - Follow the implementation plan exactly
   - Use code examples provided in the PRP
   - Match patterns from referenced files
   - Create all required components

3. **Phase 2: Testing**
   - Write unit tests for all new functions
   - Create integration tests as specified
   - Run the test suite
   - If tests fail, fix issues and re-run
   - Continue iterating until all tests pass

4. **Phase 3: Validation Gates**
   - Run linting and fix any issues
   - Run type checking (if applicable)
   - Check code coverage meets requirements
   - Run performance tests if specified
   - Ensure all validation gates pass

5. **Phase 4: Documentation**
   - Update API documentation
   - Update README if user-facing changes
   - Add inline comments for complex logic
   - Create migration guide if needed

6. **Phase 5: Final Validation**
   - Re-run all tests
   - Verify no regressions
   - Check all success criteria are met
   - Review against original requirements

## Validation Loop:
```
REPEAT:
  - Run tests
  - If any fail:
    - Analyze failure
    - Fix the issue
    - Go back to REPEAT
  - If all pass:
    - Continue to next phase
```

## Important Notes:
- **IMPORTANT:** Never mark complete with failing tests
- **Proactively** handle edge cases mentioned in PRP
- Follow code examples exactly - do not deviate from patterns
- If blocked, identify specific issue and fix before proceeding
- Documentation updates are mandatory, not optional