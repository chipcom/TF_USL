// Справочники Министерства здравоохранения РФ

#include 'hbsqlit3.ch'
#include 'function.ch'
#include 'dict_error.ch'

#include 'simpleio.ch'
#include 'dbinfo.ch'

#require 'hbsqlit3'

#require 'rddsql'
#require 'sddodbc'

REQUEST SDDODBC, SQLMIX 
REQUEST HB_CODEPAGE_RU1251
Request HB_CODEPAGE_UTF8

#define COMMIT_COUNT  500

Static textBeginTrans := 'BEGIN TRANSACTION;'
Static textCommitTrans := 'COMMIT;'

/*
// 16.12.26
Function make_VMP( db, source )

  make_profil_VMP( db, source ) // ВМП. Профили медицинской помощи
  make_vid_VMP( db, source )    // Наименования видов высокотехнологичной медицинской помощи
  make_model_VMP( db, source )    // Модели пациента при оказании высокотехнологичной медицинской помощи
  make_lechenie_VMP( db, source )    // Виды лечения пациента при оказании высокотехнологичной медицинской помощи
  make_method_VMP( db, source )    // Методы лечения пациента при оказании высокотехнологичной медицинской помощи
  make_M005( db, source )    // Классификатор видов высокотехнологичной медицинской помощи
  Return Nil
*/
// 16.12.26
Function make_profil_VMP( db, source )

  Local cmdText
  Local nfile, nameRef
  Local k, j, k1, j1
  Local oXmlDoc, oXmlNode, oNode1
  Local mID, mName, mActual
  Local count := 0, cmdTextInsert := textBeginTrans

  // 1) ID, Уникальный идентификатор , Целочисленный, числовой формат, обязательное поле;
  // 2) NAME, Профиль МП, Строковое, Профиль оказываемой медицинской помощи;
  // 3) ACTUAL, Актуальность, Логическое;
  cmdText := 'CREATE TABLE profileVMP( id INTEGER PRIMARY KEY NOT NULL, name TEXT(50) )'

  nameRef := '1.2.643.5.1.13.13.99.2.1049.xml'  // может меняться из-за версий
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - ВМП. Профили медицинской помощи OID=1.2.643.5.1.13.13.99.2.1049', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE IF EXISTS profileVMP' ) == SQLITE_OK
    OutStd( 'DROP TABLE profileVMP - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE profileVMP - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE profileVMP - False' + hb_eol() )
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
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ 1 ] //  :aItems[ j ]
      If lower( oXmlNode:title ) == 'entries'
        k1 := Len( oXmlNode:aItems )
        For j1 := 1 To k1
          oNode1 := oXmlNode:aItems[ j1 ]
          If lower( oNode1:title ) == 'entry'
            mID := mo_read_xml_stroke( oNode1, 'ID', , , 'UTF8' )
            mName := mo_read_xml_stroke( oNode1, 'NAME', , , 'UTF8' )
            mActual := mo_read_xml_stroke( oNode1, 'ACTUAL', , , 'UTF8' )
            if lower( mActual ) == 'true'
              count++
              cmdTextInsert := cmdTextInsert + 'INSERT INTO profileVMP ( id, name ) VALUES('
              cmdTextInsert += '' + mID + ','
              cmdTextInsert += '"' + mName + '");'
            endif
            If count == COMMIT_COUNT
              cmdTextInsert += textCommitTrans
              sqlite3_exec( db, cmdTextInsert )
              count := 0
              cmdTextInsert := textBeginTrans
            Endif
          Endif
        Next j1
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 16.12.26
Function make_vid_VMP( db, source )

  Local cmdText
  Local nfile, nameRef
  Local k, j, k1, j1
  Local oXmlDoc, oXmlNode, oNode1
  Local mID, mName, mRazdel, d1, d2
  Local count := 0, cmdTextInsert := textBeginTrans

  // 1) ID, Уникальный идентификатор , Целочисленный, числовой формат, обязательное поле;
  // 2) NAME, Профиль МП, Строковое, Профиль оказываемой медицинской помощи;
  // 3) RAZDEL, Актуальность, Логическое;
  // 4) DATE_BEGIN, Дата начала, Дата, Дата начала действия записи;
  // 5) DATE_END, Дата окончания, Дата, Дата окончания действия записи;
  cmdText := 'CREATE TABLE vid_VMP( id INTEGER PRIMARY KEY NOT NULL, name TEXT(50), razdel TEXT(10), datebeg TEXT(10), dateend TEXT(10) )'

  nameRef := '1.2.643.5.1.13.13.99.2.359.xml'  // может меняться из-за версий
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Наименования видов высокотехнологичной медицинской помощи OID=1.2.643.5.1.13.13.99.2.359', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE IF EXISTS vid_VMP' ) == SQLITE_OK
    OutStd( 'DROP TABLE vid_VMP - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE vid_VMP - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE vid_VMP - False' + hb_eol() )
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
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ 1 ]
      If lower( oXmlNode:title ) == 'entries'
        k1 := Len( oXmlNode:aItems )
        For j1 := 1 To k1
          oNode1 := oXmlNode:aItems[ j1 ]
          If lower( oNode1:title ) == 'entry'
            mID := mo_read_xml_stroke( oNode1, 'ID', , , 'UTF8' )
            mName := mo_read_xml_stroke( oNode1, 'NAME', , , 'UTF8' )
            mRazdel := mo_read_xml_stroke( oNode1, 'RAZDEL', , , 'UTF8' )
            d1 := mo_read_xml_stroke( oNode1, 'DATE_BEGIN', , , 'UTF8' )
            d2 := mo_read_xml_stroke( oNode1, 'DATE_END', , , 'UTF8' )

            count++
            cmdTextInsert := cmdTextInsert + 'INSERT INTO vid_VMP ( id, name, razdel, datebeg, dateend ) VALUES('
            cmdTextInsert += '' + mID + ','
            cmdTextInsert += '"' + mName + '",'
            cmdTextInsert += '"' + mRazdel + '",'
            cmdTextInsert += '"' + d1 + '",'
            cmdTextInsert += '"' + d2 + '");'
            If count == COMMIT_COUNT
              cmdTextInsert += textCommitTrans
              sqlite3_exec( db, cmdTextInsert )
              count := 0
              cmdTextInsert := textBeginTrans
            Endif
          Endif
        Next j1
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil


// 16.12.26
Function make_model_VMP( db, source )

  Local cmdText
  Local nfile, nameRef
  Local k, j, k1, j1
  Local oXmlDoc, oXmlNode, oNode1
  Local mID, mModel, mRazdel, d1, d2
  Local count := 0, cmdTextInsert := textBeginTrans

  // 1) ID, Уникальный идентификатор , Целочисленный, числовой формат, обязательное поле;
  // 2) MODEL, Модель пациента, Строковое;
  // 3) RAZDEL, Актуальность, Логическое;
  // 4) DATE_BEGIN, Дата начала, Дата, Дата начала действия записи;
  // 5) DATE_END, Дата окончания, Дата, Дата окончания действия записи;
  cmdText := 'CREATE TABLE model_VMP( id INTEGER PRIMARY KEY NOT NULL, model TEXT, razdel TEXT(10), datebeg TEXT(10), dateend TEXT(10) )'

  nameRef := '1.2.643.5.1.13.13.99.2.360.xml'  // может меняться из-за версий
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Модели пациента при оказании высокотехнологичной медицинской помощи OID=1.2.643.5.1.13.13.99.2.360', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE IF EXISTS model_VMP' ) == SQLITE_OK
    OutStd( 'DROP TABLE model_VMP - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE model_VMP - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE model_VMP - False' + hb_eol() )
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
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ 1 ]
      If lower( oXmlNode:title ) == 'entries'
        k1 := Len( oXmlNode:aItems )
        For j1 := 1 To k1
          oNode1 := oXmlNode:aItems[ j1 ]
          If lower( oNode1:title ) == 'entry'
            mID := mo_read_xml_stroke( oNode1, 'ID', , , 'UTF8' )
            mModel := mo_read_xml_stroke( oNode1, 'MODEL', , , 'UTF8' )
            mRazdel := mo_read_xml_stroke( oNode1, 'RAZDEL', , , 'UTF8' )
            d1 := mo_read_xml_stroke( oNode1, 'DATE_BEGIN', , , 'UTF8' )
            d2 := mo_read_xml_stroke( oNode1, 'DATE_END', , , 'UTF8' )

            count++
            cmdTextInsert := cmdTextInsert + 'INSERT INTO model_VMP ( id, model, razdel, datebeg, dateend ) VALUES('
            cmdTextInsert += "" + mID + ","
            cmdTextInsert += "'" + mModel + "',"
            cmdTextInsert += "'" + mRazdel + "',"
            cmdTextInsert += "'" + d1 + "',"
            cmdTextInsert += "'" + d2 + "');"
            If count == COMMIT_COUNT
              cmdTextInsert += textCommitTrans
              sqlite3_exec( db, cmdTextInsert )
              count := 0
              cmdTextInsert := textBeginTrans
            Endif
          Endif
        Next j1
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 17.12.26
Function make_lechenie_VMP( db, source )

  Local cmdText
  Local nfile, nameRef
  Local k, j, k1, j1
  Local oXmlDoc, oXmlNode, oNode1
  Local mID, mTreatment, d1, d2
  Local count := 0, cmdTextInsert := textBeginTrans

  // 1) ID, Уникальный идентификатор , Целочисленный, числовой формат, обязательное поле;
  // 2) TREATMENT, Вид лечения, Строковое;
  // 3) DATE_BEGIN, Дата начала, Дата, Дата начала действия записи;
  // 4) DATE_END, Дата окончания, Дата, Дата окончания действия записи;
  cmdText := 'CREATE TABLE treatment_VMP( id INTEGER PRIMARY KEY NOT NULL, treatment TEXT, datebeg TEXT(10), dateend TEXT(10) )'

  nameRef := '1.2.643.5.1.13.13.99.2.620.xml'  // может меняться из-за версий
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Виды лечения пациента при оказании высокотехнологичной медицинской помощи OID=1.2.643.5.1.13.13.99.2.620', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE IF EXISTS treatment_VMP' ) == SQLITE_OK
    OutStd( 'DROP TABLE treatment_VMP - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE treatment_VMP - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE treatment_VMP - False' + hb_eol() )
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
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ 1 ]
      If lower( oXmlNode:title ) == 'entries'
        k1 := Len( oXmlNode:aItems )
        For j1 := 1 To k1
          oNode1 := oXmlNode:aItems[ j1 ]
          If lower( oNode1:title ) == 'entry'
            mID := mo_read_xml_stroke( oNode1, 'ID', , , 'UTF8' )
            mTreatment := mo_read_xml_stroke( oNode1, 'TREATMENT', , , 'UTF8' )
            d1 := mo_read_xml_stroke( oNode1, 'DATE_BEGIN', , , 'UTF8' )
            d2 := mo_read_xml_stroke( oNode1, 'DATE_END', , , 'UTF8' )

            count++
            cmdTextInsert := cmdTextInsert + 'INSERT INTO treatment_VMP ( id, treatment, datebeg, dateend ) VALUES('
            cmdTextInsert += "" + mID + ","
            cmdTextInsert += "'" + mTreatment + "',"
            cmdTextInsert += "'" + d1 + "',"
            cmdTextInsert += "'" + d2 + "');"
            If count == COMMIT_COUNT
              cmdTextInsert += textCommitTrans
              sqlite3_exec( db, cmdTextInsert )
              count := 0
              cmdTextInsert := textBeginTrans
            Endif
          Endif
        Next j1
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil

// 17.12.26
Function make_method_VMP( db, source )

  Local cmdText
  Local nfile, nameRef
  Local k, j, k1, j1
  Local oXmlDoc, oXmlNode, oNode1
  Local mID, mMethod, mRazdel, mObligation, d1, d2
  Local count := 0, cmdTextInsert := textBeginTrans

  // 1) ID, Уникальный идентификатор , Целочисленный, числовой формат, обязательное поле;
  // 2) METHOD, Метод лечения, Строковое;
  // 3) RAZDEL, Актуальность, Логическое;
  // 4) OBLIGATION, Признак обязательности имплантации, Целочисленное;
  // 5) DATE_BEGIN, Дата начала, Дата, Дата начала действия записи;
  // 6) DATE_END, Дата окончания, Дата, Дата окончания действия записи;
  cmdText := 'CREATE TABLE method_VMP( id INTEGER PRIMARY KEY NOT NULL, method TEXT, razdel TEXT(10), obligation INTEGER, datebeg TEXT(10), dateend TEXT(10) )'

  nameRef := '1.2.643.5.1.13.13.99.2.621.xml'  // может меняться из-за версий
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Методы лечения пациента при оказании высокотехнологичной медицинской помощи OID=1.2.643.5.1.13.13.99.2.621', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE IF EXISTS method_VMP' ) == SQLITE_OK
    OutStd( 'DROP TABLE method_VMP - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE method_VMP - Ok' + hb_eol() )
  Else
    OutStd( 'CREATE TABLE method_VMP - False' + hb_eol() )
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
      oXmlNode := oXmlDoc:aItems[ 1 ]:aItems[ 1 ]
      If lower( oXmlNode:title ) == 'entries'
        k1 := Len( oXmlNode:aItems )
        For j1 := 1 To k1
          oNode1 := oXmlNode:aItems[ j1 ]
          If lower( oNode1:title ) == 'entry'
            mID := mo_read_xml_stroke( oNode1, 'ID', , , 'UTF8' )
            mMethod := ''
            mMethod := mo_read_xml_stroke( oNode1, 'METHOD', , , 'UTF8' )
            mRazdel := mo_read_xml_stroke( oNode1, 'RAZDEL', , , 'UTF8' )
            mObligation := mo_read_xml_stroke( oNode1, 'OBLIGATION', , , 'UTF8' )
            if Empty( mObligation )
              mObligation := '0'
            endif
            d1 := mo_read_xml_stroke( oNode1, 'DATE_BEGIN', , , 'UTF8' )
            d2 := mo_read_xml_stroke( oNode1, 'DATE_END', , , 'UTF8' )

            count++
            cmdTextInsert := cmdTextInsert + 'INSERT INTO method_VMP ( id, razdel, obligation, datebeg, method, dateend ) VALUES('
            cmdTextInsert += "" + mID + ","
            cmdTextInsert += "'" + mRazdel + "',"
            cmdTextInsert += "" + mObligation + ","
            cmdTextInsert += "'" + d1 + "',"
            cmdTextInsert += "'" + AllTrim( mMethod ) + "',"
            cmdTextInsert += "'" + d2 + "');"
//if mID == '611'
//  altd()
//endif
            If count == COMMIT_COUNT
              cmdTextInsert += textCommitTrans
              sqlite3_exec( db, cmdTextInsert )
              count := 0
              cmdTextInsert := textBeginTrans
            Endif
          Endif
        Next j1
      Endif
    Next j
    If count > 0
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert )
    Endif
  Endif
  out_obrabotka_eol()
  Return Nil


