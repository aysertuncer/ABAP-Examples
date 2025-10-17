*&---------------------------------------------------------------------*
*& Report ZAYT_ADOBE_FORM_A
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAYT_ADOBE_FORM_A.

*INCLUDE ZAYT_ADOBE_FORM_A_TOP.
*INCLUDE ZAYT_ADOBE_FORM_A_MDL.
*INCLUDE ZAYT_ADOBE_FORM_A_CLASS.
*INCLUDE ZAYT_ADOBE_FORM_A_FORM.


*INITIALIZATION.
*
*
*
*AT SELECTION-SCREEN.
**  CASE sy-ucomm.
**    WHEN 'BTN_POP'.
**      PERFORM pop_up_werks.
**  ENDCASE.
*
* START-OF-SELECTION.
**  PERFORM get_data.
**  PERFORM build_fcat.
*
*
**  CALL SCREEN 0100.
*
*END-OF-SELECTION.

DATA: gs_outputparams TYPE SFPOUTPUTPARAMS,
      gv_name TYPE FPNAME,
      gv_funcname TYPE FUNCNAME,
      gs_DOCPARAMS TYPE  SFPDOCPARAMS,
      gv_IT_TOPLAM TYPE  NETWR_AK,
      gv_IT_HKTLB TYPE  ZAYT_HAK_TALEP_S,
      gv_IT_URETIM_YERI TYPE  ZSDT_HAKTLB_WERKS,
      gs_FORMOUTPUT TYPE  FPFORMOUTPUT.


START-OF-SELECTION.
gs_outputparams-NODIALOG = 'X'.
gs_outputparams-PREVIEW = 'X'.
gs_outputparams-DEST = 'LP01'.
CALL FUNCTION 'FP_JOB_OPEN'
  CHANGING
    IE_OUTPUTPARAMS       = gs_outputparams
 EXCEPTIONS
   CANCEL                = 1
   USAGE_ERROR           = 2
   SYSTEM_ERROR          = 3
   INTERNAL_ERROR        = 4
   OTHERS                = 5
          .
IF SY-SUBRC <> 0.
* Implement suitable error handling here
ENDIF.

gv_name = 'ZAYT_ADOBE_FORM'.
CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
  EXPORTING
    I_NAME                     = gv_name
 IMPORTING
   E_FUNCNAME                 = gv_funcname
          .


CALL FUNCTION gv_funcname
  EXPORTING
   /1BCDWB/DOCPARAMS        = gs_DOCPARAMS
    IT_TOPLAM                = gv_IT_TOPLAM
    IT_HKTLB                 = gv_IT_HKTLB
    IT_URETIM_YERI           = gv_IT_URETIM_YERI
 IMPORTING
   /1BCDWB/FORMOUTPUT       = gs_FORMOUTPUT
 EXCEPTIONS
   USAGE_ERROR              = 1
   SYSTEM_ERROR             = 2
   INTERNAL_ERROR           = 3
   OTHERS                   = 4
          .
IF SY-SUBRC <> 0.
* Implement suitable error handling here
ENDIF.

CALL FUNCTION 'FP_JOB_CLOSE'
* IMPORTING
*   E_RESULT             =
* EXCEPTIONS
*   USAGE_ERROR          = 1
*   SYSTEM_ERROR         = 2
*   INTERNAL_ERROR       = 3
*   OTHERS               = 4
          .
IF SY-SUBRC <> 0.
* Implement suitable error handling here
ENDIF.
