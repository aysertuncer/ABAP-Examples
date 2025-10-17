*&---------------------------------------------------------------------*
*&  Include           ZODV_AYSER_MID
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK bl1 WITH FRAME TITLE text-001.
SELECT-OPTIONS: s_vbeln FOR vbrk-vbeln OBLIGATORY,
                s_matnr FOR mara-matnr.
SELECTION-SCREEN END OF BLOCK bl1.

AT SELECTION-SCREEN.
  IF s_vbeln IS INITIAL.
    MESSAGE 'Fatura numarası zorunludur!' TYPE 'E'.
  ENDIF.

START-OF-SELECTION.
  PERFORM veri_getir.
  PERFORM renk_kontrol.
  PERFORM field.
  PERFORM layout.
  PERFORM rapor_goster.
