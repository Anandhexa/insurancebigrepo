**FREE
/*********************************************************************/
/* Program : RULEEVAL
/* Purpose : Rule Evaluation Processing
/* Source  : Mainframe CICS COBOL migration
/*********************************************************************/

ctl-opt dftactgrp(*no)
        actgrp('INSURANCE')
        option(*nodebugio : *srcstmt);

/*-------------------------------------------------------------------*/
/* Files                                                             */
/*-------------------------------------------------------------------*/
dcl-f AXARULE usage(*update) keyed;
dcl-f AXASUBM usage(*input)  keyed;
dcl-f RULEEVALDSPF workstn;

/*-------------------------------------------------------------------*/
/* Copybooks                                                         */
/*-------------------------------------------------------------------*/
 /copy QRPGLESRC,RULEEVAL

/*-------------------------------------------------------------------*/
/* Working Storage                                                   */
/*-------------------------------------------------------------------*/
dcl-s wsSubmId char(15);
dcl-s wsRuleCnt packed(3:0) inz(0);
dcl-s wsPassFlag char(1);
dcl-s wsResponse int(10) inz(0);

/*-------------------------------------------------------------------*/
/* Main Processing                                                   */
/*-------------------------------------------------------------------*/
dou *inlr;

   exfmt RULEEVALMAP;

   select;
      when *in03;
           processRequest();

      when *in05;
           searchRecords();

      when *in12;
           *inlr = *on;

      other;
           exfmt RULEEVALMAP;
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

   chain wsResponse AXARULE;
   if not %found(AXARULE);
      wsResponse = -1;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc updateRecords;

   if wsResponse >= 0;
      update AXARULE;
   endif;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc searchRecords;

   setll *loval AXASUBM;
   read AXASUBM;

   dow not %eof(AXASUBM);
      read AXASUBM;
   enddo;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc sendMap;

   exfmt RULEEVALMAP;

end-proc;
