# Product Requirements Prompt - {{FEATURE_NAME}}

## 🎯 Goal
{{HIGH_LEVEL_OBJECTIVE}}

## 👤 User Persona
- **Role:** {{USER_ROLE}}
- **Experience Level:** {{EXPERIENCE_LEVEL}}
- **Primary Need:** {{PRIMARY_NEED}}
- **Success Metric:** {{SUCCESS_METRIC}}

## 💡 Why (Business Value)
- **Problem Statement:** {{PROBLEM}}
- **Solution Impact:** {{IMPACT}}
- **ROI Justification:** {{ROI}}

## 📋 What (Technical Requirements)

### Functional Requirements
{{FUNCTIONAL_REQUIREMENTS_LIST}}

### Non-Functional Requirements
- **Performance:** {{PERFORMANCE_TARGETS}}
- **Security:** {{SECURITY_REQUIREMENTS}}
- **Scalability:** {{SCALABILITY_NEEDS}}
- **Accessibility:** {{ACCESSIBILITY_STANDARDS}}

## 🗺️ Implementation Blueprint

### Research Phase
1. **Context Gathering**
   - Analyze existing codebase patterns
   - Review similar implementations
   - Identify dependencies
   - Document constraints

2. **Technical Research**
   - API documentation review
   - Library compatibility check
   - Performance benchmarks
   - Security best practices

### Visual Architecture
```mermaid
graph TD
    A[User Input] --> B{Validation}
    B -->|Valid| C[Process]
    B -->|Invalid| D[Error Handler]
    C --> E[Store Result]
    E --> F[Return Response]
```

### Implementation Tasks (Ordered by Dependency)

#### Task 1: {{TASK_1_NAME}}
- **Action:** CREATE/UPDATE/DELETE
- **Files:** `{{FILE_PATH}}`
- **Functions:** {{FUNCTION_NAMES}}
- **Validation:** 
  ```bash
  {{VALIDATION_COMMAND}}
  ```
- **Debug Hints:** {{DEBUG_TIPS}}

#### Task 2: {{TASK_2_NAME}}
- **Action:** CREATE/UPDATE/DELETE
- **Files:** `{{FILE_PATH}}`
- **Functions:** {{FUNCTION_NAMES}}
- **Validation:**
  ```bash
  {{VALIDATION_COMMAND}}
  ```
- **Debug Hints:** {{DEBUG_TIPS}}

### Code Patterns to Follow
```{{LANGUAGE}}
// Pattern from: {{REFERENCE_FILE}}
{{CODE_PATTERN}}
```

## ✅ Validation Loop

### Level 1: Syntax & Style
```bash
# Linting
{{LINT_COMMAND}}

# Type checking
{{TYPE_CHECK_COMMAND}}

# Format check
{{FORMAT_COMMAND}}
```

### Level 2: Unit Tests
```bash
# Run unit tests
{{UNIT_TEST_COMMAND}}

# Coverage check
{{COVERAGE_COMMAND}}
```

### Level 3: Integration Tests
```bash
# Run integration tests
{{INTEGRATION_TEST_COMMAND}}

# API contract tests
{{CONTRACT_TEST_COMMAND}}
```

### Level 4: Domain-Specific Validation
- {{DOMAIN_VALIDATION_1}}
- {{DOMAIN_VALIDATION_2}}
- {{DOMAIN_VALIDATION_3}}

## ⚠️ Anti-Patterns to Avoid
1. **{{ANTI_PATTERN_1}}** - {{WHY_AVOID_1}}
2. **{{ANTI_PATTERN_2}}** - {{WHY_AVOID_2}}
3. **{{ANTI_PATTERN_3}}** - {{WHY_AVOID_3}}

## 📊 Success Criteria
- [ ] All tests pass (100% success rate)
- [ ] Code coverage > {{MIN_COVERAGE}}%
- [ ] Performance benchmarks met
- [ ] Security scan passes
- [ ] Documentation complete
- [ ] Code review approved
- [ ] {{CUSTOM_CRITERIA_1}}
- [ ] {{CUSTOM_CRITERIA_2}}

## 🚧 Risk Analysis

### Technical Risks
| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| {{RISK_1}} | {{PROB_1}} | {{IMPACT_1}} | {{MITIGATION_1}} |
| {{RISK_2}} | {{PROB_2}} | {{IMPACT_2}} | {{MITIGATION_2}} |

### Dependencies
- **External:** {{EXTERNAL_DEPS}}
- **Internal:** {{INTERNAL_DEPS}}
- **Blocking:** {{BLOCKING_DEPS}}

## 📝 Implementation Notes
- **Naming Convention:** {{NAMING_CONVENTION}}
- **File Placement:** {{FILE_STRUCTURE}}
- **Error Handling:** {{ERROR_STRATEGY}}
- **Logging Strategy:** {{LOGGING_APPROACH}}

## 🔄 Rollback Plan
1. {{ROLLBACK_STEP_1}}
2. {{ROLLBACK_STEP_2}}
3. {{ROLLBACK_STEP_3}}

## 📚 References
- **Documentation:** {{DOC_LINKS}}
- **Similar Implementation:** {{REFERENCE_CODE}}
- **Design Patterns:** {{PATTERN_REFS}}

---

## Claude Code Execution Instructions

**IMPORTANT:** This is a complete specification. Follow these steps exactly:

1. **Research First** - Read all referenced files and documentation
2. **Validate Context** - Ensure all dependencies are available
3. **Implement Sequentially** - Follow task order strictly
4. **Test Continuously** - Run validation after each task
5. **Document Changes** - Update relevant documentation

**Proactively:**
- Handle edge cases mentioned in risk analysis
- Apply security best practices
- Optimize for performance targets
- Maintain consistent code style

**Devil's Advocate Check:**
Before marking complete, verify:
- Have all edge cases been handled?
- Are there any security vulnerabilities?
- Will this scale to production load?
- Is the code maintainable?
- Are there any undocumented assumptions?

**DO NOT** mark this PRP complete until ALL validation levels pass and ALL success criteria are checked.