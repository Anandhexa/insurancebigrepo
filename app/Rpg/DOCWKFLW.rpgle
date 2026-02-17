**FREE
/*********************************************************************/
/* Program : DOCWKFLW
/* Purpose : Document Workflow Processing
/* Source  : Mainframe CICS COBOL migration
/*********************************************************************/

ctl-opt dftactgrp(*no)
        actgrp('INSURANCE')
        option(*nodebugio : *srcstmt);

/*-------------------------------------------------------------------*/
/* Files                                                             */
/*-------------------------------------------------------------------*/
dcl-f AXADOC usage(*update) keyed;
dcl-f AXAWORKFL usage(*input)  keyed;
dcl-f DOCWKFLWDSPF workstn;

/*-------------------------------------------------------------------*/
/* Copybooks                                                         */
/*-------------------------------------------------------------------*/
 /copy QRPGLESRC,DOCWKFLW

/*-------------------------------------------------------------------*/
/* Working Storage                                                   */
/*-------------------------------------------------------------------*/
dcl-s wsDocId char(15);
dcl-s wsStepId char(10);
dcl-s wsStepStatus char(10);
dcl-s wsResponse int(10) inz(0);

/*-------------------------------------------------------------------*/
/* Main Processing                                                   */
/*-------------------------------------------------------------------*/
dou *inlr;

   exfmt DOCWKFLWMAP;

   select;
      when *in03;
           processRequest();

      when *in05;
           searchRecords();

      when *in12;
           *inlr = *on;

      other;
           exfmt DOCWKFLWMAP;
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

   chain wsResponse AXADOC;
   if not %found(AXADOC);
      wsResponse = -1;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc updateRecords;

   if wsResponse >= 0;
      update AXADOC;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc searchRecords;

   setll *loval AXAWORKFL;
   read AXAWORKFL;

   dow not %eof(AXAWORKFL);
      read AXAWORKFL;
   enddo;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc sendMap;

   exfmt DOCWKFLWMAP;

end-proc;
