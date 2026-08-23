#include 'hbsqlit3.ch'
#include 'function.ch'
#include 'dict_error.ch'

#require 'hbsqlit3'

#define COMMIT_COUNT  500

Static textBeginTrans := 'BEGIN TRANSACTION;'
Static textCommitTrans := 'COMMIT;'

// 23.08.26
Function make_okato( db, source )

  make_okatod( db, source )
  make_okatoo( db, source )
  make_okator( db, source )
  make_okatos( db, source )

  Return Nil

// 23.08.26
function make_okatod( db, source )

//  OKATO, C, 2 ; NAME, C, 72 ; KOL, N, 3;

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mOKATO, mNAME, mKOL
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE okatod( okato TEXT(2), name TEXT(72), kol INTEGER, PRIMARY KEY ( okato ) )'

  table := 'okatod'
  nameRef := '_okatod.dbf'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - _okatod Справочник ____', 'RU866' )	
  Endif

  create_table( db, table, cmdText )
/*
  oXmlDoc := HXMLDoc():Read( nfile )
  IF ! Empty( oXmlDoc:aItems )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if 'ZAP' == Upper( oXmlNode:title )
        mUIDMO := mo_read_xml_stroke( oXmlNode, 'UIDMO', )
        if SubStr( mUIDMO, 1, 2 ) == '34'
          mIDADDRESS := mo_read_xml_stroke( oXmlNode, 'IDADDRESS', )
          mUIDSPMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'UIDSPMO', )
          mN_DOC := read_xml_stroke_1251_to_utf8( oXmlNode, 'N_DOC', )
          mADDR := read_xml_stroke_1251_to_utf8( oXmlNode, 'ADDR', )
          mADDR_GAR := read_xml_stroke_1251_to_utf8( oXmlNode, 'ADDR_GAR', )

          count++
          cmdTextInsert += 'INSERT INTO f038( idaddress, uidmo, uidspmo, n_doc, addr, addr_gar ) VALUES(' ;
          + "" + mIDADDRESS + "," ;
          + "'" + mUIDMO + "'," ;
          + "'" + mUIDSPMO + "'," ;
          + "'" + mN_DOC + "'," ;
          + "'" + mADDR + "'," ;
          + "'" + mADDR_GAR + "');"
          If count == COMMIT_COUNT
            cmdTextInsert += textCommitTrans
            sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
            count := 0
            cmdTextInsert := textBeginTrans
          Endif
        endif
      endif
    next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
    Endif
  endif
*/
  out_obrabotka_eol()

  return Nil

// 23.08.26
function make_okatoo( db, source )

//    OKATO, C, 5; NAME, C, 72; FL_VIBOR, N,  2; FL_ZAGOL, N, 2; TIP, N, 2; SELO, N, 2;

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mOKATO, mNAME, mFL_VIBOR, mFL_ZAGOL, mTIP, mSELO
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE okatoo( okato TEXT(5), name TEXT(72), fl_vibor INTEGER, fl_zagol INTEGER, tip INTEGER, selo INTEGER, PRIMARY KEY ( okato ) )'

  table := 'okatoo'
  nameRef := '_okatoo.dbf'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - okatoo ', 'RU866' )	
  Endif

  create_table( db, table, cmdText )
/*
  oXmlDoc := HXMLDoc():Read( nfile )
  IF ! Empty( oXmlDoc:aItems )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if 'ZAP' == Upper( oXmlNode:title )
        mMCOD := mo_read_xml_stroke( oXmlNode, 'MCOD', )
        if SubStr( mMCOD, 1, 2 ) == '34'
          mIDMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'IDMO', )
          mOID_MO := read_xml_stroke_1251_to_utf8( oXmlNode, 'OID_MO', )
          mUIDMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'UIDMO', )
          mN_DOC := read_xml_stroke_1251_to_utf8( oXmlNode, 'N_DOC', )
          count++
          cmdTextInsert += 'INSERT INTO f037( idmo, oid_mo, mcod, uidmo, n_doc ) VALUES(' ;
          + "'" + mIDMO + "'," ;
          + "'" + mOID_MO + "'," ;
          + "'" + mMCOD + "'," ;
          + "'" + mUIDMO + "'," ;
          + "'" + mN_DOC + "');"
          If count == COMMIT_COUNT
            cmdTextInsert += textCommitTrans
            sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
            count := 0
            cmdTextInsert := textBeginTrans
          Endif
        endif
      endif
    next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
    Endif
  endif
*/
  out_obrabotka_eol()

  return Nil

// 23.08.26
function make_okator( db, source )

//  OKATO, C, 2 ; NAME, C, 72 ;

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mOKATO, mNAME
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE okator( okato TEXT(2), name TEXT(72), PRIMARY KEY ( okato ) )'

  table := 'okator'
  nameRef := '_okator.dbf'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - okator Справочник', 'RU866' )	
  Endif

  create_table( db, table, cmdText )
/*
  oXmlDoc := HXMLDoc():Read( nfile )
  IF ! Empty( oXmlDoc:aItems )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if 'ZAP' == Upper( oXmlNode:title )
        mUIDSPMO := mo_read_xml_stroke( oXmlNode, 'UIDSPMO', )
        if SubStr( mUIDSPMO, 1, 2 ) == '34'
          mIDADDRESS := mo_read_xml_stroke( oXmlNode, 'IDADDRESS', )
          mMPVID := mo_read_xml_stroke( oXmlNode, 'MPVID', )
          mMPUSL := mo_read_xml_stroke( oXmlNode, 'MPUSL', )
          mMPROF := mo_read_xml_stroke( oXmlNode, 'MPROF', )

          count++
          cmdTextInsert += 'INSERT INTO f034( uidspmo, idaddress, mpvid, mpusl, mprof ) VALUES(' ;
          + "'" + mUIDSPMO + "'," ;
          + "" + mIDADDRESS + "," ;
          + "" + mMPVID + "," ;
          + "" + mMPUSL + "," ;
          + "" + mMPROF + ");"
          If count == COMMIT_COUNT
            cmdTextInsert += textCommitTrans
            sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
            count := 0
            cmdTextInsert := textBeginTrans
          Endif
        endif
      endif
    next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
    Endif
  endif
*/
  out_obrabotka_eol()

  return Nil

// 23.08.26
Function make_okatos( db, source )

//  UIDSPMO, C, 17 ; IDSPMO, C, 17 ; NAM_SK, C, 80 ; NAM_SPMO, C, 150 ; OSP, C, 1;

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mOKATO, mNAME, mFL_VIBOR, mFL_ZAGOL, mTIP, mSELO, mFL_N
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE okatos( okato TEXT(11), name TEXT(72), fl_vibor INTEGER, fl_zagol INTEGER, tip INTEGER, selo INTEGER, fl_n INTEGER, PRIMARY KEY ( okato ) )'

  table := 'okatos'
  nameRef := '_okatos.dbf'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - okatos Справочник', 'RU866' )	
  Endif

  create_table( db, table, cmdText )
/*
  oXmlDoc := HXMLDoc():Read( nfile )
  IF ! Empty( oXmlDoc:aItems )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    FOR j := 1 TO k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      IF 'ZAP' == Upper( oXmlNode:title )
        mUIDSPMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'UIDSPMO', )
        mOSP := read_xml_stroke_1251_to_utf8( oXmlNode, 'OSP', )
        if SubStr( mUIDSPMO, 1, 2 ) == '34' .and. mOSP == '0'
          mIDSPMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'IDSPMO', )
          mNameSk := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_SK_SPMO', )
          mNameSPMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_SPMO', )

          count++
          cmdTextInsert += 'INSERT INTO f033( uidspmo, idspmo, nam_sk, nam_spmo, osp ) VALUES(' ;
          + "'" + mUIDSPMO + "'," ;
          + "'" + mIDSPMO + "'," ;
          + "'" + mNameSk + "'," ;
          + "'" + mNameSPMO + "'," ;
          + "'" + mOSP + "');"
          If count == COMMIT_COUNT
            cmdTextInsert += textCommitTrans
            sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
            count := 0
            cmdTextInsert := textBeginTrans
          Endif
        endif
      ENDIF
    NEXT j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
    Endif
  endif
*/
  out_obrabotka_eol()

  return nil