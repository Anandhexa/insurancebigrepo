**FREE
/*********************************************************************/
/* Program : DOCSEARCH
/* Purpose : Document Search and Retrieval
/* Source  : Mainframe CICS COBOL migration
/*********************************************************************/

ctl-opt dftactgrp(*no)
        actgrp('INSURANCE')
        option(*nodebugio : *srcstmt);

/*-------------------------------------------------------------------*/
/* Files                                                             */
/*-------------------------------------------------------------------*/
dcl-f AXADOC usage(*update) keyed;
dcl-f AXAINDEX usage(*input)  keyed;
dcl-f DOCSEARCHDSPF workstn;

/*-------------------------------------------------------------------*/
/* Copybooks                                                         */
/*-------------------------------------------------------------------*/
 /copy QRPGLESRC,DOCSEARCH

/*-------------------------------------------------------------------*/
/* Working Storage                                                   */
/*-------------------------------------------------------------------*/
dcl-s wsSearchKey char(30);
dcl-s wsDocType char(10);
dcl-s wsResultCnt packed(5:0) inz(0);
dcl-s wsResponse int(10) inz(0);

/*-------------------------------------------------------------------*/
/* Main Processing                                                   */
/*-------------------------------------------------------------------*/
dou *inlr;

   exfmt DOCSEARCHMAP;

   select;
      when *in03;
           processRequest();

      when *in05;
           searchRecords();

      when *in12;
           *inlr = *on;

      other;
           exfmt DOCSEARCHMAP;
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

   setll *loval AXAINDEX;
   read AXAINDEX;

   dow not %eof(AXAINDEX);
      read AXAINDEX;
   enddo;

end-proc;

/*-------------------------------------------------------------------*/
dcl-proc sendMap;

   exfmt DOCSEARCHMAP;

end-proc;
