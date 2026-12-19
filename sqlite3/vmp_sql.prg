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

#define COMMIT_COUNT  500

Static textBeginTrans := 'BEGIN TRANSACTION;'
Static textCommitTrans := 'COMMIT;'

// 18.12.26
Function make_VMP( db, source )

  make_profil_VMP( db, source ) // ВМП. Профили медицинской помощи
  make_vid_VMP( db, source )    // Наименования видов высокотехнологичной медицинской помощи
  make_model_VMP( db, source )    // Модели пациента при оказании высокотехнологичной медицинской помощи
  make_treatment_VMP( db, source )    // Виды лечения пациента при оказании высокотехнологичной медицинской помощи
  make_method_VMP( db, source )    // Методы лечения пациента при оказании высокотехнологичной медицинской помощи

  make_M005( db, source )    // Классификатор видов высокотехнологичной медицинской помощи

  Return Nil
// 18.12.26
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
  cmdText := 'CREATE TABLE profile_VMP( id INTEGER PRIMARY KEY NOT NULL, name TEXT(50) )'

  nameRef := '1.2.643.5.1.13.13.99.2.1049.xml'  // может меняться из-за версий
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - ВМП. Профили медицинской помощи OID=1.2.643.5.1.13.13.99.2.1049', 'RU866' )	
  Endif

  If sqlite3_exec( db, 'DROP TABLE IF EXISTS profile_VMP' ) == SQLITE_OK
    OutStd( 'DROP TABLE profile_VMP - Ok' + hb_eol() )
  Endif

  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE profile_VMP - Ok' + hb_eol() )
  Else
    out_error( CREATE_TABLE_ERROR, 'profile_VMP' )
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
              cmdTextInsert := cmdTextInsert + 'INSERT INTO profile_VMP ( id, name ) VALUES('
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

// 18.12.26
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
    out_error( CREATE_TABLE_ERROR, 'vid_VMP' )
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

// 18.12.26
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
    out_error( CREATE_TABLE_ERROR, 'model_VMP' )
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

// 18.12.26
Function make_treatment_VMP( db, source )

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
    out_error( CREATE_TABLE_ERROR, 'treatment_VMP' )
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

// 18.12.26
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
    out_error( CREATE_TABLE_ERROR, 'method_VMP' )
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

// 19.12.26
function make_M005( db, source )

  Local cmdText, cmdIndex
  Local nfile, nameRef
  Local count := 0, cmdTextInsert := textBeginTrans
  Local k, j, k1, j1
  Local oXmlDoc, oXmlNode, oNode1
  Local mID, mID_Profile, mID_Name, mICD10, mID_Model, mID_Treatment
  Local mID_Method, mGroup, mPart, mFinance, mSort, d1, d2, d_end_year
  Local d1_1, d2_1
  Local max_length := 0

  //  1) ID, Код, Целочисленное, Уникальный идентификатор, Обязательное;
  //  2) PROFILE, Профиль МП, Строковое, Профиль оказываемой медицинской помощи;
  //  3) ID_PROFILE, Код профиля МП, Целочисленное, Соответствует уникальному идентификатору записи справочника «ВМП. Профили медицинской помощи» (OID 1.2.643.5.1.13.13.99.2.1049);
  //  4) NAME, Наименование вида ВМП, Строковое;
  //  5) ID_NAME, Код наименования вида ВМП, Целочисленное, Соответствует уникальному идентификатору записи справочника «Наименования видов высокотехнологичной медицинской помощи» (OID 1.2.643.5.1.13.13.99.2.359);
  //  6) ICD_10, МКБ-10, Строковое;
  //  7) MODEL, Модель пациента, Строковое;
  //  8) ID_MODEL, Код модели пациента, Целочисленное, Соответствует уникальному идентификатору записи справочника «Модели пациента при оказании высокотехнологичной медицинской помощи» (OID 1.2.643.5.1.13.13.99.2.360);
  //  9) TREATMENT, Вид лечения, Строковое;
  //  10) ID_TREATMENT, Код вида лечения, Целочисленное, Соответствует уникальному идентификатору записи справочника «Виды лечения пациента при оказании высокотехнологичной медицинской помощи» (OID 1.2.643.5.1.13.13.99.2.620);
  //  11) METHOD, Метод лечения, Строковое;
  //  12) ID_METHOD, Код метода лечения, Целочисленное, Соответствует уникальному идентификатору записи справочника «Методы лечения пациента при оказании высокотехнологичной медицинской помощи» (OID 1.2.643.5.1.13.13.99.2.621);
  //  13) GROUP, Группа ВМП, Целочисленное;
  //  14) PART, Раздел, Целочисленное, Признак, определяющий включение ВМП в базовую программу обязательного медицинского страхования (1 – включена; 2 – не включена), дополнительно в 2022 году выделен раздел 3, описывающий виды ВМП с использованием ряда уникальных методов лечения, финансовое обеспечение которых осуществляется за счет бюджетных ассигнований бюджета ФФОМС;
  //  15) FINANCE, Норматив финансовых затрат, Строковое;
  //  16) SORT, Сортировка, Целочисленное, порядок сортировки;
  //  17) DATE_BEGIN, Дата начала, Дата, Дата начала действия записи;
  //  18) DATE_END, Дата окончания, Дата, Дата окончания действия записи;

//  cmdText := 'CREATE TABLE m005( id INTEGER PRIMARY KEY NOT NULL, id_profile INTEGER, id_name INTEGER, '
//  cmdText += 'icd10 TEXT(6), id_model INTEGER, id_treatment INTEGER, id_method INTEGER, i_group INTEGER, '
//  cmdText += 'part INTEGER, finance TEXT(20), sort INTEGER, date_begin TEXT(10), date_end TEXT(10), '
  cmdText := 'CREATE TABLE m005( id INTEGER PRIMARY KEY NOT NULL, id_profile INTEGER, id_name INTEGER, '
  cmdText += 'icd_10 TEXT(6), id_model INTEGER, id_treatment INTEGER, id_method INTEGER, i_group INTEGER, '
  cmdText += 'part INTEGER, date_begin TEXT(10), date_end TEXT(10), '
  cmdText += 'FOREIGN KEY (id_profile) REFERENCES profile_VMP (id), '
  cmdText += 'FOREIGN KEY (id_name) REFERENCES vid_VMP (id), '
  cmdText += 'FOREIGN KEY (id_model) REFERENCES model_VMP (id), '
  cmdText += 'FOREIGN KEY (id_treatment) REFERENCES treatment_VMP (id), '
  cmdText += 'FOREIGN KEY (id_method) REFERENCES method_VMP (id) ) '

  cmdIndex := 'CREATE INDEX idx_icd_10 ON m005(icd_10);'

  nameRef := '1.2.643.5.1.13.13.11.1493.xml'  // может меняться из-за версий
  nfile := source + nameRef
  If ! hb_vfExists( nfile )
    out_error( FILE_NOT_EXIST, nfile )
    Return Nil
  Else
    out_utf8_to_str( nameRef + ' - Классификатор видов высокотехнологичной медицинской помощи M005', 'RU866' )
  Endif

  If sqlite3_exec( db, 'DROP TABLE IF EXISTS m005' ) == SQLITE_OK
    OutStd( 'DROP TABLE m005 - Ok' + hb_eol() )
  Endif
  If sqlite3_exec( db, cmdText ) == SQLITE_OK
    OutStd( 'CREATE TABLE m005 - Ok' + hb_eol() )
  Else
    out_error( CREATE_TABLE_ERROR, 'M005' )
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
      If "ENTRIES" == Upper( oXmlNode:title )
        k1 := Len( oXmlNode:aItems )
        For j1 := 1 To k1
          oNode1 := oXmlNode:aItems[ j1 ]
          If "ENTRY" == Upper( oNode1:title )
            mID := mo_read_xml_stroke( oNode1, 'ID', , , 'utf8' )
            mID_Profile := mo_read_xml_stroke( oNode1, 'ID_PROFILE', , , 'utf8' )
            mID_Name := mo_read_xml_stroke( oNode1, 'ID_NAME', , , 'utf8' )
            mICD10 := mo_read_xml_stroke( oNode1, 'ICD_10', , , 'utf8' )
            mID_Model := mo_read_xml_stroke( oNode1, 'ID_MODEL', , , 'utf8' )
            mID_Treatment := mo_read_xml_stroke( oNode1, 'ID_TREATMENT', , , 'utf8' )
            mID_Method := mo_read_xml_stroke( oNode1, 'ID_METHOD', , , 'utf8' )
            mGroup := mo_read_xml_stroke( oNode1, 'GROUP', , , 'utf8' )
            mPart := mo_read_xml_stroke( oNode1, 'PART', , , 'utf8' )
            mFinance := mo_read_xml_stroke( oNode1, 'FINANCE', , , 'utf8' )
            mSort := mo_read_xml_stroke( oNode1, 'SORT', , , 'utf8' )

            max_length := Max( max_length, Len( mICD10 ) )

            Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
            d1_1 := CToD( mo_read_xml_stroke( oNode1, 'DATE_BEGIN', , , 'utf8' ) )
            d2_1 := CToD( mo_read_xml_stroke( oNode1, 'DATE_END', , , 'utf8' ) )
            Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
            d1 := hb_ValToStr( d1_1 )
            d2 := hb_ValToStr( d2_1 )
            d_end_year := Year( d2_1 )

            if d_end_year >= 2026
              count++
//              cmdTextInsert := cmdTextInsert + "INSERT INTO m005( id, id_profile, id_name, "
//              cmdTextInsert += "icd10, id_model, id_treatment, id_method, i_group, "
//              cmdTextInsert += "part, finance, sort, date_begin, date_end ) VALUES("
              cmdTextInsert := cmdTextInsert + "INSERT INTO m005( id, id_profile, id_name, "
              cmdTextInsert += "icd_10, id_model, id_treatment, id_method, i_group, "
              cmdTextInsert += "part, date_begin, date_end ) VALUES("
              cmdTextInsert += "" + mID + ","
              cmdTextInsert += "" + mID_Profile + ","
              cmdTextInsert += "" + mID_Name + ","
              cmdTextInsert += "'" + mICD10 + "',"
              cmdTextInsert += "" + mID_Model + ","
              cmdTextInsert += "" + mID_Treatment + ","
              cmdTextInsert += "" + mID_Method + ","
              cmdTextInsert += "" + mGroup + ","
              cmdTextInsert += "" + mPart + ","
//              cmdTextInsert += "'" + mFinance + "',"
//              cmdTextInsert += "" + mSort + ","
              cmdTextInsert += "'" + d1 + "',"
              cmdTextInsert += "'" + d2 + "');"
              If count == COMMIT_COUNT
                cmdTextInsert += textCommitTrans
                sqlite3_exec( db, cmdTextInsert )
                count := 0
                cmdTextInsert := textBeginTrans
              Endif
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

  If sqlite3_exec( db, cmdIndex ) == SQLITE_OK
    OutStd( 'CREATE INDEX for m005 idx_icd_10 - Ok' + hb_eol() )
  Else
    out_error( CREATE_TABLE_ERROR, 'idx_icd_10' )
    Return Nil
  Endif

  out_utf8_to_str( hb_eol() + 'Максимальная длина - ' + Str( max_length ), 'RU866' )

  out_obrabotka_eol()
  return nil

