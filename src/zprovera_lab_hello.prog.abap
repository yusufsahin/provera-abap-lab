*&---------------------------------------------------------------------*
*& Report zprovera_lab_hello
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zprovera_lab_hello.

WRITE: / 'Hello ABAP!,Test...',
       / 'GitHub and SAP integration test.',
       / 'System:', sy-sysid,
       / 'ABAP Release:', sy-saprl.
