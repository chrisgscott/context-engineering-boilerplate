# Command: setup-context

Complete the Context Engineering setup for this AI-ready project.

## Steps:

1. **Detect Project Stack**
   - Check for package.json, requirements.txt, go.mod, Cargo.toml
   - If none found, ask user for their stack

2. **Generate CLAUDE.md**
   - Ask user about:
     - Main project purpose/description
     - Key coding conventions they want enforced
     - Testing framework preferences
     - Documentation standards
   - Create a comprehensive CLAUDE.md with:
     - Project context and rules
     - Code structure guidelines
     - Testing requirements
     - Task completion workflow
     - Style conventions
     - Power keywords (IMPORTANT, Proactively, etc.)

3. **Create INITIAL.md Template**
   - Set up example-driven requirements template
   - Include sections for FEATURE, EXAMPLES, DOCUMENTATION, OTHER
   - Add placeholder for first feature

4. **Set Up Permissions**
   - Create .claude/settings.local.json with safe defaults:
     - Edit, Read, Write
     - Git operations (add, commit, status, diff)
     - Package manager commands (npm, pip, go, cargo)
     - Test runners

5. **Install Default Commands**
   - Create /generate-prp command
   - Create /execute-prp command
   - Create /quality-gate command
   - Create /doc-update command

6. **Configure Starter Subagents**
   - Documentation Manager
   - Validation Gatekeeper
   - Code Reviewer

7. **Set Up Basic Hooks**
   - Tool usage logger
   - Post-PRP test runner

8. **Final Setup**
   - Create README.md with project overview
   - Initialize git repository if not present
   - Display setup summary and next steps

Remember to:
- Be interactive and ask for user preferences
- Use sensible defaults but allow customization
- Create working examples that match the project stack
- Ensure all generated content follows Context Engineering best practices