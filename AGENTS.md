

\# Provera ABAP Lab - Agent Instructions



\## Target Environment



\- SAP NetWeaver AS ABAP 7.52 SP04

\- ABAP Language: Standard ABAP

\- SAP SID: NPL

\- Development Package: ZPROVERA\_LAB

\- Customer Namespace: Z\*

\- Version Control: Git and abapGit

\- Static Analysis: abaplint

\- Source Directory: src/



\## Development Rules



\- Ensure compatibility with ABAP 7.52.

\- Follow Clean ABAP principles.

\- Prefer ABAP Objects over procedural programming.

\- Apply SOLID principles where appropriate.

\- Keep business logic separate from presentation.

\- Prefer testable and maintainable implementations.

\- Use dependency injection when appropriate.

\- Use meaningful class, method and variable names.

\- Do not invent SAP APIs or standard objects.

\- Do not use unsupported ABAP Cloud features.

\- Preserve abapGit file structure and XML metadata.



\## Testing and Quality



\- Run abaplint.cmd after every implementation.

\- Resolve all introduced lint errors.

\- Create ABAP Unit tests for business logic.

\- Include positive, negative and boundary test cases.

\- Do not claim SAP activation or runtime success

&#x20; without actual SAP verification.



\## Agent Workflow



1\. Understand the requirements.

2\. Inspect existing source code.

3\. Prepare an implementation plan.

4\. Implement the changes.

5\. Create or update unit tests.

6\. Run abaplint.cmd.

7\. Review git diff.

8\. Report validation results.

9\. Wait for approval before commit and push.



\## Security



\- Never store credentials or tokens in source files.

\- Never commit passwords or environment secrets.

\- Never modify standard SAP objects.

\- Never access production systems.

\- Never execute destructive operations without approval.

\- Restrict development to the authorized Z namespace.



\## Git Rules



\- Preserve existing user changes.

\- Use descriptive commit messages.

\- Do not force push.

\- Do not commit or push without explicit approval.

\- Keep changes focused on the assigned task.



\## Definition of Done



\- Requirements are implemented.

\- ABAP 7.52 compatibility is maintained.

\- abaplint reports no introduced issues.

\- Unit tests are provided where applicable.

\- Changes are reviewed.

\- SAP activation and runtime tests are verified separately.



