# Command: quality-gate

Run comprehensive quality checks and iterate until all pass.

## Usage
`/quality-gate`

## Steps:

1. **Run Test Suite**
   - Execute all unit tests
   - Execute all integration tests
   - Report coverage percentage
   - If any fail, fix and re-run

2. **Code Quality Checks**
   - Run linter (eslint, pylint, etc.)
   - Fix all linting errors
   - Run formatter if available
   - Check for code smells

3. **Type Checking** (if applicable)
   - Run type checker (TypeScript, mypy, etc.)
   - Fix all type errors
   - Ensure proper type annotations

4. **Security Scan**
   - Check for exposed secrets
   - Scan dependencies for vulnerabilities
   - Review for common security issues

5. **Documentation Check**
   - Verify all public functions have docs
   - Check README is up to date
   - Ensure API docs match implementation

6. **Performance Check** (if benchmarks exist)
   - Run performance tests
   - Compare against baselines
   - Flag any regressions

## Iteration Loop:
```
WHILE (any check fails):
  1. Identify the failure
  2. Fix the issue
  3. Re-run the failed check
  4. If pass, continue to next check
  5. If fail, repeat from step 1
```

## Success Criteria:
- ✅ All tests pass (100%)
- ✅ Zero linting errors
- ✅ Zero type errors
- ✅ No security vulnerabilities
- ✅ Documentation complete
- ✅ Performance acceptable

## Output:
Generate a summary report:
```
Quality Gate Results:
--------------------
Tests: ✅ Passed (45/45)
Coverage: ✅ 87% (minimum: 80%)
Linting: ✅ No errors
Type Check: ✅ No errors
Security: ✅ No issues
Docs: ✅ Complete

Status: PASSED - Ready for review
```

## Important:
- **IMPORTANT:** Do not skip any failing checks
- **Proactively** fix issues rather than reporting them
- Iterate until everything passes
- This gate ensures production-ready code