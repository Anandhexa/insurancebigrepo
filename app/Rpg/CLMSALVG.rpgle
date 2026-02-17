**FREE
/*********************************************************************/
/* Program : CLMSALVG
/* Purpose : Claim Salvage Processing
/* Source  : Mainframe CICS COBOL migration
/*********************************************************************/

ctl-opt dftactgrp(*no)
        actgrp('INSURANCE')
        option(*nodebugio : *srcstmt);

/*-------------------------------------------------------------------*/
/* Files                                                             */
/*-------------------------------------------------------------------*/
dcl-f AXACLAIMS usage(*update) keyed;
dcl-f AXASALVAGE usage(*input)  keyed;
dcl-f CLMSALVGDSPF workstn;

/*-------------------------------------------------------------------*/
/* Copybooks                                                         */
/*-------------------------------------------------------------------*/
 /copy QRPGLESRC,CLMSALVG

/*-------------------------------------------------------------------*/
/* Working Storage                                                   */
/*-------------------------------------------------------------------*/
dcl-s wsClaimId char(15);
dcl-s wsSalvageAmt packed(12:2) inz(0);
dcl-s wsSalvDate char(8);
dcl-s wsResponse int(10) inz(0);

/*-------------------------------------------------------------------*/
/* Main Processing                                                   */
/*-------------------------------------------------------------------*/
dou *inlr;

   exfmt CLMSALVGMAP;

   select;
      when *in03;
           processRequest();

      when *in05;
           searchRecords();

      when *in12;
           *inlr = *on;

      other;
           exfmt CLMSALVGMAP;
   endsl;

enddo;

*inlr = *on;
return;

/*-------------------------------------------------------------------*/
/* Procedures                                                        */
/*-------------------------------------------------------------------*/
dcl-proc processRequest;

   validateInput();
   readData();
   updateRecords();
   sendMap();

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc validateInput;

   wsResponse = 0;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc readData;

   chain wsResponse AXACLAIMS;
   if not %found(AXACLAIMS);
      wsResponse = -1;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc updateRecords;

   if wsResponse >= 0;
      update AXACLAIMS;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc searchRecords;

   setll *loval AXASALVAGE;
   read AXASALVAGE;

   dow not %eof(AXASALVAGE);
      read AXASALVAGE;
   enddo;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc sendMap;

   exfmt CLMSALVGMAP;

end-proc;
