**FREE
/*********************************************************************/
/* Program : ALERTCONF
/* Purpose : Alert Configuration Processing
/* Source  : Mainframe CICS COBOL migration
/*********************************************************************/

ctl-opt dftactgrp(*no)
        actgrp('INSURANCE')
        option(*nodebugio : *srcstmt);

/*-------------------------------------------------------------------*/
/* Files                                                             */
/*-------------------------------------------------------------------*/
dcl-f AXAALERT usage(*update) keyed;
dcl-f AXACONFIG usage(*input)  keyed;
dcl-f ALERTCONFDSPF workstn;

/*-------------------------------------------------------------------*/
/* Copybooks                                                         */
/*-------------------------------------------------------------------*/
 /copy QRPGLESRC,ALERTCONF

/*-------------------------------------------------------------------*/
/* Working Storage                                                   */
/*-------------------------------------------------------------------*/
dcl-s wsAlertType char(10);
dcl-s wsThreshold char(20);
dcl-s wsEnabled char(1);
dcl-s wsResponse int(10) inz(0);

/*-------------------------------------------------------------------*/
/* Main Processing                                                   */
/*-------------------------------------------------------------------*/
dou *inlr;

   exfmt ALERTCONFMAP;

   select;
      when *in03;
           processRequest();

      when *in05;
           searchRecords();

      when *in12;
           *inlr = *on;

      other;
           exfmt ALERTCONFMAP;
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

   chain wsResponse AXAALERT;
   if not %found(AXAALERT);
      wsResponse = -1;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc updateRecords;

   if wsResponse >= 0;
      update AXAALERT;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc searchRecords;

   setll *loval AXACONFIG;
   read AXACONFIG;

   dow not %eof(AXACONFIG);
      read AXACONFIG;
   enddo;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc sendMap;

   exfmt ALERTCONFMAP;

end-proc;
