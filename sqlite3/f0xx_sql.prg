#include 'hbsqlit3.ch'
#include 'function.ch'
#include 'dict_error.ch'

#require 'hbsqlit3'

#define COMMIT_COUNT  500

Static textBeginTrans := 'BEGIN TRANSACTION;'
Static textCommitTrans := 'COMMIT;'

// 23.08.26
Function make_f0xx( db, source, destination )

  make_f002( db, source )
  make_f006( db, source )
  make_f010( db, source )
  make_f011( db, source )
  make_f014( db, source )
  make_f019( db, source )

//  make_f031( source, destination )
//  make_f032( source, destination )
//  make_f033( source, destination )
//  make_f034( source, destination )
//  make_f037( source, destination )
//  make_f038( source, destination )

  make_f031s( db, source )
  make_f032s( db, source )
  make_f033s( db, source )
  make_f034s( db, source )
  make_f037s( db, source )
  make_f038s( db, source )

  Return Nil

// 28.05.26
Function make_f002( db, source )

  // TF_OKATO,  "C", 5, 0  // Код субъекта РФ по ОКАТО
  // SMOCOD,    "C", 5, 0  // Код СМО в ЕРСМО
  // NAM_SMOP,  "C", 1000, 0 // Наименование организации (полное)
  // NAM_SMOK,  "C", 250, 0 // Наименование организации (краткое)
  // INN,       "C", 12, 0  // ИНН
  // OGRN,      "C", 15, 0  // ОГРН
  // ORG,       "N", 1, 0  // Тип организации: 1 – головная; 2 – филиал

  Local cmdText
  Local k, j, err
  Local nfile, nameRef
  Local oXmlDoc, oXmlNode
  Local mTF_OKATO, mSMOCOD, mNAM_SMOP, mNAM_SMOK, mINN, mOGRN, mORG
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f002( tf_okato TEXT(5), smocod TEXT(5), nam_smop TEXT, nam_smok TEXT, inn TEXT(12), ogrn TEXT(15), org INTEGER )'

  nameRef := 'F002.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Единый реестр страховых медицинских организаций, осуществляющих деятельность в сфере обязательного медицинского страхования. Реестр СМО', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE if EXISTS f002' ) == SQLITE_OK
    OutStd( 'DROP TABLE f002 - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE f002 - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE f002 - False' + hb_eol() )
    Return Nil
  Endif

  oXmlDoc := hxmldoc():read( nfile )
  If Empty( oXmlDoc:aItems )
    out_error( FILE_READ_ERROR, nfile )
    Return Nil
  Else
    out_obrabotka( nfile )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    For j := 1 To k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]

      If oXmlNode:title == 'insCompany'
        mTF_OKATO := read_xml_stroke_1251_to_utf8( oXmlNode, 'TF_OKATO' )
        mSMOCOD := read_xml_stroke_1251_to_utf8( oXmlNode, 'SMOCOD' )
        mNAM_SMOP := mo_read_xml_stroke( oXmlNode, 'NAM_SMOP', , , 'UTF8' )
        mNAM_SMOK := mo_read_xml_stroke( oXmlNode, 'NAM_SMOK', , , 'UTF8' )
        mINN := read_xml_stroke_1251_to_utf8( oXmlNode, 'INN' )
        mOGRN := read_xml_stroke_1251_to_utf8( oXmlNode, 'OGRN' )
        mORG := read_xml_stroke_1251_to_utf8( oXmlNode, 'ORG' )

        count++
        cmdTextInsert += 'INSERT INTO f002( tf_okato, smocod, inn, ogrn, org, nam_smok, nam_smop ) VALUES( ' ;
          + "'" + mTF_OKATO + "'," ;
          + "'" + mSMOCOD + "'," ;
          + "'" + mINN + "'," ;
          + "'" + mOGRN + "'," ;
          + "" + mORG + "," ;
          + "'" + AllTrim( mNAM_SMOK ) + "'," ;
          + "'" + AllTrim( mNAM_SMOP ) + "' );"
        If count == COMMIT_COUNT
          cmdTextInsert += textCommitTrans
          err := sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
          count := 0
          cmdTextInsert := textBeginTrans
        Endif
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()

  Return Nil

// 27.05.26
Function make_f019( db, source )

  // TF_OKATO,  "C", 5, 0  // Код субъекта РФ по ОКАТО
  // ORGTYPEE,  "C", 1, 0  // Тип организации: 0 – ФОМС; 1 – ТФОМС; 2 – СМО
  // ORGCOD,    "N", 5, 0  // Уникальный порядковый номер организации в справочнике
  // NAM_ORGP,  "C", 250, 0 // Наименование организации (полное)
  // NAM_ORGK,  "C", 250, 0 // Наименование организации (краткое)
  // TF_KOD,    "C", 2, 0  // Код ТФОМС из Справоч¬ника территориальных фондов ОМС (F001)
  // SMOCOD,    "C", 5, 0  // Код СМО в ЕРСМО
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0   // Дата окончания действия записи

  Local cmdText
  Local k, j
  Local nfile, nameRef
  Local oXmlDoc, oXmlNode
  Local mTF_OKATO, mORGTYPE, mORGCOD, mNAM_ORGP, mNAM_ORGK, mTF_KOD, mSMOCOD, d1, d2, d1_1, d2_1
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f019( tf_okato TEXT(5), orgtype TEXT(5), orgcod INTEGER, nam_orgp TEXT, nam_orgk TEXT, tf_kod TEXT(2), smocod TEXT(5), datebeg TEXT(10), dateend TEXT(10) )'

  nameRef := 'F019.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Справочник организаций, осуществляющих оплату медицинской помощи по обязательному медицинскому страхованию (РersAccOrg)', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE if EXISTS f019' ) == SQLITE_OK
    OutStd( 'DROP TABLE f019 - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE f019 - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE f019 - False' + hb_eol() )
    Return Nil
  Endif

  oXmlDoc := hxmldoc():read( nfile )
  If Empty( oXmlDoc:aItems )
    out_error( FILE_READ_ERROR, nfile )
    Return Nil
  Else
    out_obrabotka( nfile )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    For j := 1 To k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      If 'ZAP' == Upper( oXmlNode:title )
        mTF_OKATO := read_xml_stroke_1251_to_utf8( oXmlNode, 'TF_OKATO' )
        mORGTYPE := read_xml_stroke_1251_to_utf8( oXmlNode, 'ORGTYPE' )
        mORGCOD := read_xml_stroke_1251_to_utf8( oXmlNode, 'ORGCOD' )
        mNAM_ORGP := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_ORGP' )
        mNAM_ORGK := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_ORGK' )
        mTF_KOD := read_xml_stroke_1251_to_utf8( oXmlNode, 'TF_KOD' )
        mSMOCOD := read_xml_stroke_1251_to_utf8( oXmlNode, 'SMOCOD' )

        Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
        d1_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEBEG' ) )
        d2_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEEND' ) )
        Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
        d1 := hb_ValToStr( d1_1 )
        d2 := hb_ValToStr( d2_1 )

        count++
//  cmdText := 'CREATE TABLE f019( tf_okato TEXT(5), orgtype TEXT(5), orgcod INTEGER, nam_orgp TEXT, nam_orgk TEXT, tf_kod TEXT(2), smocod TEXT(5), datebeg TEXT(10), dateend TEXT(10) )'
        cmdTextInsert += 'INSERT INTO f019( tf_okato, orgtype, orgcod, nam_orgp, nam_orgk, tf_kod, smocod, datebeg, dateend) VALUES(' ;
          + "'" + mTF_OKATO + "'," ;
          + "'" + mORGTYPE + "'," ;
          + "'" + mORGCOD + "'," ;
          + "'" + AllTrim( mNAM_ORGP ) + "'," ;
          + "'" + AllTrim( mNAM_ORGK ) + "'," ;
          + "'" + mTF_KOD + "'," ;
          + "'" + mSMOCOD + "'," ;
          + "'" + d1 + "'," ;
          + "'" + d2 + "');"
        If count == COMMIT_COUNT
          cmdTextInsert += textCommitTrans
          sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
          count := 0
          cmdTextInsert := textBeginTrans
        Endif
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 26.03.26
function make_f038( source, destination )

  local _f038 := { ;
    { 'IDADDRESS', 'N',  19, 0 }, ;
    { 'UIDMO',     'C',  17, 0 }, ;
    { 'UIDSPMO',   'C',  17, 0 }, ;
    { 'N_DOC',     'C',  32, 0 }, ;
    { 'ADDR',      'C', 250, 0 }, ;
    { 'ADDR_GAR',  'C',  36, 0 } ;
  }
  local oXmlDoc, oXmlNode
  local cAlias, nameRef, nfile, k, j
  local mUIDMO   //  , mMCOD

  cAlias := 'F038'
  nameRef := 'F038.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F038 Справочник адресов оказания медицинской помощи (ADDRMP)', 'RU866' )	
  Endif

  dbcreate( destination + '_mo_f038', _f038 )
  dbUseArea( .t., , destination + '_mo_f038', cAlias, .f., .f. )
  ( cAlias )->(dbGoTop())

  oXmlDoc := HXMLDoc():Read( nfile )
  IF Empty( oXmlDoc:aItems )
    ( cAlias )->( dbCloseArea() )
  else
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if "ZAP" == Upper( oXmlNode:title )
//        mMCOD := mo_read_xml_stroke( oXmlNode, 'MCOD', )
//        if SubStr( mMCOD, 1, 2 ) == '34'
        mUIDMO := mo_read_xml_stroke( oXmlNode, 'UIDMO', )
        if SubStr( mUIDMO, 1, 2 ) == '34'
          ( cAlias )->( dbAppend() )
          ( cAlias )->IDADDRESS := val( mo_read_xml_stroke( oXmlNode, 'IDADDRESS', ) )
          ( cAlias )->UIDMO := mo_read_xml_stroke( oXmlNode, 'UIDMO', )
          ( cAlias )->UIDSPMO := mo_read_xml_stroke( oXmlNode, 'UIDSPMO', )
          ( cAlias )->N_DOC := mo_read_xml_stroke( oXmlNode, 'N_DOC', )
          ( cAlias )->ADDR := mo_read_xml_stroke( oXmlNode, 'ADDR', )
          ( cAlias )->ADDR_GAR := mo_read_xml_stroke( oXmlNode, 'ADDR_GAR', )
        endif
      endif
    next j
  endif
  out_obrabotka_eol()

  ( cAlias )->( dbCloseArea() )

  return Nil

// 26.03.26
function make_f037( source, destination )

  local _f037 := { ;
    { 'IDMO',      'C',  17, 0 }, ;
    { 'OID_MO',    'C',  35, 0 }, ;
    { 'MCOD',      'C',   6, 0 }, ;
    { 'UIDMO',     'C',  17, 0 }, ;
    { 'N_DOC',     'C',  32, 0 } ;
  }
  local oXmlDoc, oXmlNode
  local cAlias, nameRef, nfile, k, j
  local mMCOD

  cAlias := 'F037'
  nameRef := 'F037.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F037 лицензий медицинских организаций (LicMO)', 'RU866' )	
  Endif

  dbcreate( destination + '_mo_f037', _f037 )
  dbUseArea( .t., , destination + '_mo_f037', cAlias, .f., .f. )
  ( cAlias )->(dbGoTop())

  oXmlDoc := HXMLDoc():Read( nfile )
  IF Empty( oXmlDoc:aItems )
    ( cAlias )->( dbCloseArea() )
  else
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if "ZAP" == Upper( oXmlNode:title )
        mMCOD := mo_read_xml_stroke( oXmlNode, 'MCOD', )
        if SubStr( mMCOD, 1, 2 ) == '34'
          ( cAlias )->( dbAppend() )
          ( cAlias )->MCOD := mMCOD
          ( cAlias )->IDMO := mo_read_xml_stroke( oXmlNode, 'IDMO', )
          ( cAlias )->OID_MO := mo_read_xml_stroke( oXmlNode, 'OID_MO', )
          ( cAlias )->UIDMO := mo_read_xml_stroke( oXmlNode, 'UIDMO', )
          ( cAlias )->N_DOC := mo_read_xml_stroke( oXmlNode, 'N_DOC', )
        endif
      endif
    next j
  endif
  out_obrabotka_eol()

  ( cAlias )->( dbCloseArea() )

  return Nil

// 28.03.26
function make_f031( source, destination )

  local _f031 := { ;
    { 'IDMO',      'C',  17, 0 }, ;
    { 'NAM_MOP',   'C', 250, 0 }, ;
    { 'NAM_MOK',   'C',  50, 0 }, ;
    { 'OID_MO',    'C',  35, 0 }, ;
    { 'ADDR_J_GAR','C',  36, 0 } ;
  }
  local oXmlDoc, oXmlNode
  local cAlias, nameRef, nfile, k, j
  local mOKTMO  //  , mIDMO

  cAlias := 'F031'
  nameRef := 'F031.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F031 Единый реестр медицинских организаций (ERMO)', 'RU866' )	
  Endif

  dbcreate( destination + '_mo_f031', _f031 )
  dbUseArea( .t., , destination + '_mo_f031', cAlias, .f., .f. )
  ( cAlias )->(dbGoTop())

  oXmlDoc := HXMLDoc():Read( nfile )
  IF Empty( oXmlDoc:aItems )
    ( cAlias )->( dbCloseArea() )
  else
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if "ZAP" == Upper( oXmlNode:title )
//        mIDMO := mo_read_xml_stroke( oXmlNode, 'IDMO', )
//        if SubStr( mIDMO, 1, 2 ) == '34'
        mOKTMO := mo_read_xml_stroke( oXmlNode, 'OKTMO', )
        if SubStr( mOKTMO, 1, 2 ) == '18'
          ( cAlias )->( dbAppend() )
          ( cAlias )->IDMO := mo_read_xml_stroke( oXmlNode, 'IDMO', )
          ( cAlias )->NAM_MOP := substr( mo_read_xml_stroke( oXmlNode, 'NAM_MOP', ), 1, 250 )
          ( cAlias )->NAM_MOK := substr( mo_read_xml_stroke( oXmlNode, 'NAM_MOK', ), 1, 50 )
          ( cAlias )->OID_MO := mo_read_xml_stroke( oXmlNode, 'OID_MO', )
          ( cAlias )->ADDR_J_GAR := mo_read_xml_stroke( oXmlNode, 'ADDR_J_GAR', )
        endif
      endif
    next j
  endif
  out_obrabotka_eol()

  ( cAlias )->( dbCloseArea() )

  return Nil

// 25.01.26
Function make_f033( source, destination )

  local _f033 := { ;
    { 'UIDSPMO',  'C',  17, 0 }, ;
    { 'IDSPMO',   'C',  17, 0 }, ;
    { 'NAM_SK',   'C',  80, 0 }, ;
    { 'NAM_SPMO', 'C', 150, 0 },  ;
    { 'OSP',      'C',   1, 0 } ;
  }
  local oXmlDoc, oXmlNode
  local cAlias, nameRef, nfile, k, j
  local mUIDSPMO, mOSP

  cAlias := 'F033'
  nameRef := 'F033.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F033 Справочник структурных подразделений медицинских организаций, осуществляющих деятельность в сфере обязательного медицинского страхования (SPMO)', 'RU866' )	
  Endif

  dbcreate( destination + '_mo_f033', _f033)
  dbUseArea( .t., , destination + '_mo_f033', cAlias, .f., .f. )
  ( cAlias )->(dbGoTop())

  oXmlDoc := HXMLDoc():Read( nfile )
  IF Empty( oXmlDoc:aItems )
    ( cAlias )->( dbCloseArea() )
  else
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    FOR j := 1 TO k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      IF "ZAP" == Upper( oXmlNode:title )
        mUIDSPMO := mo_read_xml_stroke( oXmlNode, 'UIDSPMO', )
        mOSP := mo_read_xml_stroke( oXmlNode, 'OSP', )
        if SubStr( mUIDSPMO, 1, 2 ) == '34' .and. mOSP == '0'
          ( cAlias )->( dbAppend() )
          ( cAlias )->UIDSPMO := mUIDSPMO
          ( cAlias )->IDSPMO := mo_read_xml_stroke( oXmlNode, 'IDSPMO', )
          ( cAlias )->OSP := mOSP
          ( cAlias )->NAM_SK := substr( mo_read_xml_stroke( oXmlNode, 'NAM_SK_SPMO', ), 1, 80 )
          ( cAlias )->NAM_SPMO := substr( mo_read_xml_stroke( oXmlNode, 'NAM_SPMO', ), 1, 150 )
        endif
      ENDIF
    NEXT j
  endif
  out_obrabotka_eol()

  ( cAlias )->( dbCloseArea() )

  return nil

// 28.03.26
function make_f034( source, destination )

  local _f034 := { ;
    { 'UIDSPMO',  'C',  17, 0 }, ;
    { 'IDADDRESS','N',  19, 0 }, ;
    { 'MPVID',    'N',   4, 0 }, ;
    { 'MPUSL',    'N',   2, 0 }, ;
    { 'MPROF',    'N',   3, 0 }  ;
  }
  local oXmlDoc, oXmlNode
  local cAlias, nameRef, nfile, k, j
  local mUIDSPMO

  cAlias := 'F034'
  nameRef := 'F034.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F034 Справочник видов, условий и профилей медицинской помощи, оказываемой МО (VUP)', 'RU866' )	
  Endif

  dbcreate( destination + '_mo_f034', _f034 )
  dbUseArea( .t., , destination + '_mo_f034', cAlias, .f., .f. )
  ( cAlias )->(dbGoTop())

  oXmlDoc := HXMLDoc():Read( nfile )
  IF Empty( oXmlDoc:aItems )
    ( cAlias )->( dbCloseArea() )
  else
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if "ZAP" == Upper( oXmlNode:title )
        mUIDSPMO := mo_read_xml_stroke( oXmlNode, 'UIDSPMO', )
        if SubStr( mUIDSPMO, 1, 2 ) == '34'
          ( cAlias )->( dbAppend() )
          ( cAlias )->UIDSPMO := mUIDSPMO
          ( cAlias )->IDADDRESS := val( mo_read_xml_stroke( oXmlNode, 'IDADDRESS', ) )
          ( cAlias )->MPVID := val( mo_read_xml_stroke( oXmlNode, 'MPVID', ) )
          ( cAlias )->MPUSL := val( mo_read_xml_stroke( oXmlNode, 'MPUSL', ) )
          ( cAlias )->MPROF := val( mo_read_xml_stroke( oXmlNode, 'MPROF', ) )
        endif
      endif
    next j
  endif
  out_obrabotka_eol()

  ( cAlias )->( dbCloseArea() )

  return Nil

// 25.01.26
Function make_f032( source, destination )

  local _f032 := { ;
    { 'UIDMO',    'C',  17, 0 }, ;
    { 'IDMO',     'C',  17, 0 }, ;
    { 'MCOD',     'C',   6, 0 }, ;
    { 'OSP',      'C',   1, 0 }, ;
    { 'NAMEMOK',  'C',  50, 0 }, ;
    { 'NAMEMOP',  'C', 150, 0 }, ;
    { 'ADDRESS',  'C', 250, 0 }, ;
    { 'DBEGIN',   'D',   8, 0 }, ;
    { 'DEND',     'D',   8, 0 } ;
  }
//    { 'NAME_MOK', 'C',  50, 0 }, ;
//    { 'NAME_MOP', 'C', 150, 0 }  ;

  local oXmlDoc, oXmlNode
  local cAlias, nameRef, nfile, k, j
  local mMcod

  cAlias := 'F032'
  nameRef := 'F032.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Реестр медицинских организаций, осуществляющих деятельность в сфере обязательного медицинского страхования (TRMO) ', 'RU866' )	
  Endif

  dbcreate( destination + '_mo_f032', _f032)
  dbUseArea( .t.,, destination + '_mo_f032', cAlias, .f., .f. )
  ( cAlias )->(dbGoTop())

  oXmlDoc := HXMLDoc():Read( nfile )
  IF Empty( oXmlDoc:aItems )
    ( cAlias )->( dbCloseArea() )
  else
    Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    FOR j := 1 TO k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      IF "ZAP" == Upper( oXmlNode:title )
//        mOSP := mo_read_xml_stroke( oXmlNode, 'OSP', )
        mMcod := mo_read_xml_stroke( oXmlNode, 'MCOD', )
//        if SubStr( mMcod, 1, 2 ) == '34'  // 
          ( cAlias )->( dbAppend() )
          ( cAlias )->UIDMO := mo_read_xml_stroke( oXmlNode, 'UIDMO', )
          ( cAlias )->IDMO := mo_read_xml_stroke( oXmlNode, 'IDMO', )
          ( cAlias )->MCOD := mMcod // mo_read_xml_stroke( oXmlNode, 'MCOD', )
          ( cAlias )->OSP := mo_read_xml_stroke( oXmlNode, 'OSP', )
          ( cAlias )->NAMEMOK := mo_read_xml_stroke( oXmlNode, 'NAM_MOK', )
          ( cAlias )->NAMEMOP := mo_read_xml_stroke( oXmlNode, 'NAM_MOP', )
          ( cAlias )->ADDRESS := mo_read_xml_stroke( oXmlNode, 'JURADDRESS_ADDRESS', )
          ( cAlias )->DBEGIN := CToD( mo_read_xml_stroke( oXmlNode, 'DATEBEG', ) )
          ( cAlias )->DEND := CToD( mo_read_xml_stroke( oXmlNode, 'DATEEND', ) )
//        endif
      ENDIF
    NEXT j
    Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
  endif
  out_obrabotka_eol()

  ( cAlias )->( dbCloseArea() )

  return nil

// 01.09.23
Function make_f006( db, source )

  // IDVID,       "N",      2,      0  // Код вида контроля
  // VIDNAME,     "C",    350,      0  // Наименование вида контроля
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0   // Дата окончания действия записи

  Local cmdText
  Local k, j
  Local nfile, nameRef
  Local oXmlDoc, oXmlNode
  Local mIDVID, mVidname, d1, d2, d1_1, d2_1
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f006(idvid INTEGER, vidname TEXT, datebeg TEXT(10), dateend TEXT(10))'

  nameRef := 'F006.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Классификатор видов контроля (VidExp)', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE if EXISTS f006' ) == SQLITE_OK
    OutStd( 'DROP TABLE f006 - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE f006 - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE f006 - False' + hb_eol() )
    Return Nil
  Endif

  oXmlDoc := hxmldoc():read( nfile )
  If Empty( oXmlDoc:aItems )
    out_error( FILE_READ_ERROR, nfile )
    Return Nil
  Else
    out_obrabotka( nfile )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    For j := 1 To k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      If 'ZAP' == Upper( oXmlNode:title )
        mIDVID := read_xml_stroke_1251_to_utf8( oXmlNode, 'IDVID' )
        mVidname := read_xml_stroke_1251_to_utf8( oXmlNode, 'VIDNAME' )

        Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
        d1_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEBEG' ) )
        d2_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEEND' ) )
        Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
        d1 := hb_ValToStr( d1_1 )
        d2 := hb_ValToStr( d2_1 )

        count++
        cmdTextInsert += 'INSERT INTO f006(idvid, vidname, datebeg, dateend) VALUES(' ;
          + "" + AllTrim( Str( Val( mIDVID ) ) ) + "," ;
          + "'" + mVidname + "'," ;
          + "'" + d1 + "'," ;
          + "'" + d2 + "');"
        If count == COMMIT_COUNT
          cmdTextInsert += textCommitTrans
          sqlite3_exec( db, cmdTextInsert )
          count := 0
          cmdTextInsert := textBeginTrans
        Endif
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 01.09.23
Function make_f010( db, source )

  // KOD_TF,       "C",      2,      0  // Код ТФОМС
  // KOD_OKATO,     "C",    5,      0  // Код по ОКАТО (Приложение А O002).
  // SUBNAME,     "C",    254,      0  // Наименование субъекта РФ
  // OKRUG,     "N",        1,      0  // Код федерального округа
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0   // Дата окончания действия записи

  Local cmdText
  Local k, j
  Local nfile, nameRef
  Local oXmlDoc, oXmlNode
  Local mKOD_TF, mKOD_OKATO, mSubname, mOkrug, d1, d2, d1_1, d2_1
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f010(kod_tf TEXT(2), kod_okato TEXT(5), subname TEXT, okrug INTEGER, datebeg TEXT(10), dateend TEXT(10))'

  nameRef := 'F010.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Классификатор субъектов Российской Федерации (Subekti)', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE if EXISTS f010' ) == SQLITE_OK
    OutStd( 'DROP TABLE f010 - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE f010 - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE f010 - False' + hb_eol() )
    Return Nil
  Endif

  oXmlDoc := hxmldoc():read( nfile )
  If Empty( oXmlDoc:aItems )
    out_error( FILE_READ_ERROR, nfile )
    Return Nil
  Else
    out_obrabotka( nfile )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    For j := 1 To k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      If 'ZAP' == Upper( oXmlNode:title )
        mKOD_TF := read_xml_stroke_1251_to_utf8( oXmlNode, 'KOD_TF' )
        mKOD_OKATO := read_xml_stroke_1251_to_utf8( oXmlNode, 'KOD_OKATO' )
        mSubname := read_xml_stroke_1251_to_utf8( oXmlNode, 'SUBNAME' )
        mOkrug := read_xml_stroke_1251_to_utf8( oXmlNode, 'OKRUG' )

        Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
        d1_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEBEG' ) )
        d2_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEEND' ) )
        Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
        d1 := hb_ValToStr( d1_1 )
        d2 := hb_ValToStr( d2_1 )

        count++
        cmdTextInsert += 'INSERT INTO f010(kod_tf, kod_okato, subname, okrug, datebeg, dateend) VALUES(' ;
          + "'" + mKOD_TF + "'," ;
          + "'" + mKOD_OKATO + "'," ;
          + "'" + mSubname + "'," ;
          + "" + AllTrim( Str( Val( mOkrug ) ) ) + "," ;
          + "'" + d1 + "'," ;
          + "'" + d2 + "');"
        If count == COMMIT_COUNT
          cmdTextInsert += textCommitTrans
          sqlite3_exec( db, cmdTextInsert )
          count := 0
          cmdTextInsert := textBeginTrans
        Endif
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 01.09.23
Function make_f011( db, source )

  // IDDoc,       "C",      2,      0  // Код типа документа
  // DocName,     "C",    254,      0  // Наименование типа документа
  // DocSer,     "C",    10,      0  // Маска серии документа
  // DocNum,     "C",      20,      0  // Маска номера документа
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0   // Дата окончания действия записи

  Local cmdText
  Local k, j
  Local nfile, nameRef
  Local oXmlDoc, oXmlNode
  Local mIDDoc, mDocName, mDocSer, mDocNum, d1, d2, d1_1, d2_1
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f011(iddoc TEXT(2), docname TEXT, docser TEXT(10), docnum TEXT(20), datebeg TEXT(10), dateend TEXT(10))'

  nameRef := 'F011.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Классификатор типов документов, удостоверяющих личность (Tipdoc)', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE if EXISTS f011' ) == SQLITE_OK
    OutStd( 'DROP TABLE f011 - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE f011 - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE f011 - False' + hb_eol() )
    Return Nil
  Endif

  oXmlDoc := hxmldoc():read( nfile )
  If Empty( oXmlDoc:aItems )
    out_error( FILE_READ_ERROR, nfile )
    Return Nil
  Else
    out_obrabotka( nfile )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    For j := 1 To k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      If 'ZAP' == Upper( oXmlNode:title )
        mIDDoc := read_xml_stroke_1251_to_utf8( oXmlNode, 'IDDoc' )
        mDocName := read_xml_stroke_1251_to_utf8( oXmlNode, 'DocName' )
        mDocSer := read_xml_stroke_1251_to_utf8( oXmlNode, 'DocSer' )
        mDocNum := read_xml_stroke_1251_to_utf8( oXmlNode, 'DocNum' )

        Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
        d1_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEBEG' ) )
        d2_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEEND' ) )
        Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
        d1 := hb_ValToStr( d1_1 )
        d2 := hb_ValToStr( d2_1 )

        count++
        cmdTextInsert += 'INSERT INTO f011(iddoc, docname, docser, docnum, datebeg, dateend) VALUES(' ;
          + "'" + mIDDoc + "'," ;
          + "'" + mDocName + "'," ;
          + "'" + mDocSer + "'," ;
          + "'" + mDocNum + "'," ;
          + "'" + d1 + "'," ;
          + "'" + d2 + "');"
        If count == COMMIT_COUNT
          cmdTextInsert += textCommitTrans
          sqlite3_exec( db, cmdTextInsert )
          count := 0
          cmdTextInsert := textBeginTrans
        Endif
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 01.09.23
Function make_f014( db, source )

  // Kod,       "N",      3,      0  // Код ошибки
  // IDVID,     "N",    1,      0  // Код вида контроля, резервное поле
  // Naim,     "C",    1000,      0  // Наименование причины отказа
  // Osn,     "C",      20,      0  // Основание отказа
  // Komment,     "C",      100,      0  // Служебный комментарий
  // KodPG,     "C",      20,      0  // Код по форме N ПГ
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0   // Дата окончания действия записи

  Local cmdText
  Local k, j
  Local nfile, nameRef
  Local oXmlDoc, oXmlNode
  Local mKod, mIDVID, mNaim, mOsn, mKomment, mKodPG, d1, d2, d1_1, d2_1
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f014(kod INTEGER, idvid INTEGER, naim BLOB, osn TEXT(20), komment BLOB, kodpg TEXT(20), datebeg TEXT(10), dateend TEXT(10))'

  nameRef := 'F014.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Классификатор причин отказа в оплате медицинской помощи (OplOtk)', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE if EXISTS f014' ) == SQLITE_OK
    OutStd( 'DROP TABLE f014 - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE f014 - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE f014 - False' + hb_eol() )
    Return Nil
  Endif

  oXmlDoc := hxmldoc():read( nfile )
  If Empty( oXmlDoc:aItems )
    out_error( FILE_READ_ERROR, nfile )
    Return Nil
  Else
    out_obrabotka( nfile )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    For j := 1 To k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      If 'ZAP' == Upper( oXmlNode:title )
        mKod := read_xml_stroke_1251_to_utf8( oXmlNode, 'Kod' )
        mIDVID := read_xml_stroke_1251_to_utf8( oXmlNode, 'IDVID' )
        mNaim := read_xml_stroke_1251_to_utf8( oXmlNode, 'Naim' )
        mOsn := read_xml_stroke_1251_to_utf8( oXmlNode, 'Osn' )
        mKomment := read_xml_stroke_1251_to_utf8( oXmlNode, 'Komment' )
        mKodPG := read_xml_stroke_1251_to_utf8( oXmlNode, 'KodPG' )

        Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
        d1_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEBEG' ) )
        d2_1 := CToD( read_xml_stroke_1251_to_utf8( oXmlNode, 'DATEEND' ) )
        Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
        d1 := hb_ValToStr( d1_1 )
        d2 := hb_ValToStr( d2_1 )

        count++
        cmdTextInsert += 'INSERT INTO f014(kod, idvid, naim, osn, komment, kodpg, datebeg, dateend) VALUES(' ;
          + "" + AllTrim( Str( Val( mKod ) ) ) + "," ;
          + "" + AllTrim( Str( Val( mIDVID ) ) ) + "," ;
          + "'" + mNaim + "'," ;
          + "'" + mOsn + "'," ;
          + "'" + mKomment + "'," ;
          + "'" + mKodPG + "'," ;
          + "'" + d1 + "'," ;
          + "'" + d2 + "');"
        If count == COMMIT_COUNT
          cmdTextInsert += textCommitTrans
          sqlite3_exec( db, cmdTextInsert )
          count := 0
          cmdTextInsert := textBeginTrans
        Endif
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 23.05.26
function make_f038s( db, source )

//  IDADDRESS, N, 19 ; UIDMO, C, 17 ; UIDSPMO, C, 17 ; N_DOC, C, 32 ; ADDR, C,250 ; ADDR_GAR, C, 36;

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mIDADDRESS, mUIDMO, mUIDSPMO, mN_DOC, mADDR, mADDR_GAR
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f038( idaddress INTEGER, uidmo TEXT(17), uidspmo TEXT(17), n_doc TEXT(32), addr TEXT, addr_gar TEXT(36), PRIMARY KEY ( idaddress, uidspmo ) )'

  table := 'f038'
  nameRef := 'F038.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F038 Справочник адресов оказания медицинской помощи (ADDRMP)', 'RU866' )	
  Endif

  create_table( db, table, cmdText )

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
  out_obrabotka_eol()

  return Nil

// 23.05.26
function make_f037s( db, source )

//    IDMO, C, 17; OID_MO, C, 35; MCOD, C,  6; UIDMO, C, 17; N_DOC, C, 32;

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mIDMO, mOID_MO, mMCOD, mUIDMO, mN_DOC
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f037( idmo TEXT(17), oid_mo TEXT(35), mcod TEXT(6), uidmo TEXT(17), n_doc TEXT(32), PRIMARY KEY ( uidmo, n_doc ) )'

  table := 'f037'
  nameRef := 'F037.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F037 лицензий медицинских организаций (LicMO)', 'RU866' )	
  Endif

  create_table( db, table, cmdText )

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
  out_obrabotka_eol()

  return Nil

// 23.05.26
function make_f034s( db, source )

//  UIDSPMO, C, 17 ; IDADDRESS, N, 19 ; MPVID, N, 4 ; MPUSL, N, 2 ; MPROF, N, 3

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mUIDSPMO, mIDADDRESS, mMPVID, mMPUSL, mMPROF
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f034( uidspmo TEXT(17), idaddress INTEGER, mpvid INTEGER, mpusl INTEGER, mprof INTEGER )'

  table := 'f034'
  nameRef := 'F034.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F034 Справочник видов, условий и профилей медицинской помощи, оказываемой МО (VUP)', 'RU866' )	
  Endif

  create_table( db, table, cmdText )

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
  out_obrabotka_eol()

  return Nil

// 23.05.26
Function make_f033s( db, source )

//  UIDSPMO, C, 17 ; IDSPMO, C, 17 ; NAM_SK, C, 80 ; NAM_SPMO, C, 150 ; OSP, C, 1;

  Local cmdText, table
  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  local mUIDSPMO, mIDSPMO, mOSP, mNameSk, mNameSPMO  //  , dBeg, dEnd
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f033( uidspmo TEXT(17) PRIMARY KEY, idspmo TEXT(17), nam_sk TEXT, nam_spmo TEXT, osp TEXT(1) )'

  table := 'f033'
  nameRef := 'F033.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F033 Справочник структурных подразделений медицинских организаций, осуществляющих деятельность в сфере обязательного медицинского страхования (SPMO)', 'RU866' )	
  Endif

  create_table( db, table, cmdText )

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
  out_obrabotka_eol()

  return nil

// 12.08.26
Function make_f032s( db, source )

//    UIDMO, C, 17; IDMO, C, 17; MCOD, C, 6; OSP, C, 1; NAMEMOK, C, 50; NAMEMOP, C, 150;
//    ADDRESS, C, 250; DBEGIN, C, 10; DEND, C, 10

  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  Local cmdText, table

  local mUIDMO, mIDMO, mMCOD, mOSP, mNameMOK, mNameMOP, mAddress  //  , dBeg, dEnd
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f032( uidmo TEXT(17) PRIMARY KEY, region TEXT(2), idmo TEXT(17), mcod TEXT(6), osp TEXT(1), namemop TEXT, namemok TEXT, address TEXT, dbegin TEXT(10), dbend TEXT(10) )'

  table := 'f032'
  nameRef := 'F032.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Реестр медицинских организаций, осуществляющих деятельность в сфере обязательного медицинского страхования (TRMO) ', 'RU866' )	
  Endif

  create_table( db, table, cmdText )

//  cmdText := 'CREATE INDEX pk_f032_uidmo ON f032( uidmo )'
//  create_index( db, 'pk_f032_uidmo', cmdText )

  oXmlDoc := HXMLDoc():Read( nfile )
  IF ! Empty( oXmlDoc:aItems )
    Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    FOR j := 1 TO k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      IF 'ZAP' == Upper( oXmlNode:title )
        mMcod := read_xml_stroke_1251_to_utf8( oXmlNode, 'MCOD', )
        mUIDMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'UIDMO', )
        mIDMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'IDMO', )
        mOSP := read_xml_stroke_1251_to_utf8( oXmlNode, 'OSP', )
        mNameMOK := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_MOK', )
        mNameMOP := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_MOP', )
        mAddress := read_xml_stroke_1251_to_utf8( oXmlNode, 'JURADDRESS_ADDRESS', )

        count++
        cmdTextInsert += 'INSERT INTO f032( uidmo, region, idmo, mcod, osp, namemop, namemok, address ) VALUES(' ;
          + "'" + mUIDMO + "'," ;
          + "'" + SubStr( mMCOD, 1, 2 ) + "'," ;
          + "'" + mIDMO + "'," ;
          + "'" + mMCOD + "'," ;
          + "'" + mOSP + "'," ;
          + "'" + mNameMOP + "'," ;
          + "'" + mNameMOK + "'," ;
          + "'" + mAddress + "');"
        If count == COMMIT_COUNT
          cmdTextInsert += textCommitTrans
          sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
          count := 0
          cmdTextInsert := textBeginTrans
        Endif
      ENDIF
    NEXT j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
    Endif
  endif
  out_obrabotka_eol()

  return nil

// 23.05.26
function make_f031s( db, source )

//  IDMO, C, 17; NAM_MOP, C, 250; NAM_MOK, C, 50; OID_MO, C, 35; ADDR_J_GAR, C, 36

  local oXmlDoc, oXmlNode
  local nameRef, nfile, k, j
  Local cmdText, table
  local mOKTMO, midmo, mNam_MOP, mNam_MOK, mOIDMO, mAddr_J_Gar
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE f031( idmo TEXT(17) PRIMARY KEY, nam_mop TEXT, nam_mok TEXT, oid_mo TEXT(35), addr_j_gar TEXT(36) )'

  table := 'f031'
  nameRef := 'F031.xml'
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - F031 Единый реестр медицинских организаций (ERMO)', 'RU866' )	
  Endif

  create_table( db, table, cmdText )

//  cmdText := 'CREATE INDEX pk_f031_idmo ON f031( idmo )'
//  create_index( db, 'pk_f031_idmo', cmdText )

  oXmlDoc := HXMLDoc():Read( nfile )
  IF ! Empty( oXmlDoc:aItems )
    k := Len( oXmlDoc:aItems[ 1 ]:aItems )
    for j := 1 to k
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ j ]
      if 'ZAP' == Upper( oXmlNode:title )
        mOKTMO := mo_read_xml_stroke( oXmlNode, 'OKTMO', )
        if SubStr( mOKTMO, 1, 2 ) == '18'
          midmo := read_xml_stroke_1251_to_utf8( oXmlNode, 'IDMO' )
          mNam_MOP := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_MOP' )
          mNam_MOK := read_xml_stroke_1251_to_utf8( oXmlNode, 'NAM_MOK' )
          mOIDMO := read_xml_stroke_1251_to_utf8( oXmlNode, 'OID_MO' )
          mAddr_J_Gar := read_xml_stroke_1251_to_utf8( oXmlNode, 'ADDR_J_GAR' )

          count++
          cmdTextInsert += 'INSERT INTO f031( idmo, nam_mop, nam_mok, oid_mo, addr_j_gar ) VALUES(' ;
            + "'" + midmo + "'," ;
            + "'" + mNam_MOP + "'," ;
            + "'" + mNam_MOK + "'," ;
            + "'" + mOIDMO + "'," ;
            + "'" + mAddr_J_Gar + "');"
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

  out_obrabotka_eol()

  return Nil
