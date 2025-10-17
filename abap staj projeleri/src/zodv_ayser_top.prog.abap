*&---------------------------------------------------------------------*
*&  Include           ZODV_AYSER_TOP
*&---------------------------------------------------------------------*

TABLES : vbrk,vbap,mara,vbrp,makt, vbak.


TYPES: BEGIN OF gty_rapor_ciktisi,
         vbeln_va   TYPE vbeln_va,
         posnr_va   TYPE posnr_va,
         erdat      TYPE erdat,
         vbeln_vf   TYPE vbeln_vf,
         posnr_vf   TYPE posnr_vf,
         fkdat      TYPE fkdat,
         matnr      TYPE matnr,
         maktx      TYPE maktx,
         kwmeng     TYPE kwmeng,
         ntgew      TYPE ntgew,
         brgew      TYPE brgew,
         netwr      TYPE netwr,
         mwsbp      TYPE mwsbp,
         meins      TYPE meins,
         LINE_COLOR TYPE char4,
       END OF  gty_rapor_ciktisi.

  DATA: gt_rapor_ciktisi TYPE TABLE OF gty_rapor_ciktisi,
        gs_rapor_ciktisi TYPE gty_rapor_ciktisi.

DATA: gt_fieldcat TYPE slis_t_fieldcat_alv,
      gs_fieldcat TYPE slis_fieldcat_alv,
      gs_layout   TYPE slis_layout_alv.
