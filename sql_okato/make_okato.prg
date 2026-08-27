#include 'hbsqlit3.ch'
#include 'function.ch'
#include 'dict_error.ch'

#require 'hbsqlit3'

#define COMMIT_COUNT  500

Static textBeginTrans := 'BEGIN TRANSACTION;'
Static textCommitTrans := 'COMMIT;'

// 27.08.26
Function make_okato( db, source )

  make_okatod( db, source )
  make_okatoo( db, source )
  make_okator( db, source )
  make_okatos( db, source )

  Return Nil

// 25.08.26
function make_okatod( db, source )

//  OKATO, C, 2 ; NAME, C, 72 ; KOL, N, 3;

  Local cmdText, table
  local nameRef, nfile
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
  use ( nfile ) new alias okatod
  okatod->( dbGoTop() )
  do while ! okatod->( Eof() )
    mOKATO := Hb_Translate( okatod->okato, 'RU866', 'UTF8'  )
    mNAME := Hb_Translate( okatod->name, 'RU866', 'UTF8'  )
    mKOL := okatod->kol

    count++
    cmdTextInsert += 'INSERT INTO okatod( okato, name, kol ) VALUES(' ;
      + "'" + AllTrim( mOKATO ) + "'," ;
      + "'" + AllTrim( mNAME ) + "'," ;
      + "" + Str( mKOL ) + ");"
    If count == COMMIT_COUNT
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
      count := 0
      cmdTextInsert := textBeginTrans
    Endif

    okatod->( dbSkip() )
  enddo
  okatod->( dbCloseArea() )
  If count > 0
    cmdTextInsert += textCommitTrans
    sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
  Endif

  out_obrabotka_eol()

  return Nil

// 26.08.26
function make_okatoo( db, source )

//    OKATO, C, 5; NAME, C, 72; FL_VIBOR, N,  2; FL_ZAGOL, N, 2; TIP, N, 2; SELO, N, 2;

  Local cmdText, table
  local nameRef, nfile
  local mOKATO, mNAME, mFL_VIBOR, mFL_ZAGOL, mTIP, mSELO
  Local count := 0, cmdTextInsert := textBeginTrans

//  cmdText := 'CREATE TABLE okatoo( okato TEXT(5), name TEXT(72), fl_vibor INTEGER, fl_zagol INTEGER, tip INTEGER, selo INTEGER, PRIMARY KEY ( okato ) )'
  cmdText := 'CREATE TABLE okatoo( okato TEXT(5), name TEXT(72), fl_vibor INTEGER, fl_zagol INTEGER, tip INTEGER, selo INTEGER )'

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
  use ( nfile ) new alias okatoo
  okatoo->( dbGoTop() )
  do while ! okatoo->( Eof() )
    mOKATO := Hb_Translate( okatoo->okato, 'RU866', 'UTF8'  )
    mNAME := Hb_Translate( okatoo->name, 'RU866', 'UTF8'  )
    mFL_VIBOR := okatoo->fl_vibor
    mFL_ZAGOL := okatoo->fl_zagol
    mTIP := okatoo->tip
    mSELO := okatoo->selo

    count++
    cmdTextInsert += 'INSERT INTO okatoo( okato, name, fl_vibor, fl_zagol, tip, selo ) VALUES(' ;
      + "'" + AllTrim( mOKATO ) + "'," ;
      + "'" + AllTrim( mNAME ) + "'," ;
      + Str( mFL_VIBOR ) + "," ;
      + Str( mFL_ZAGOL ) + "," ;
      + Str( mTIP ) + "," ;
      + Str( mSELO ) + ");"
    If count == COMMIT_COUNT
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
      count := 0
      cmdTextInsert := textBeginTrans
    Endif

    okatoo->( dbSkip() )
  enddo
  okatoo->( dbCloseArea() )
  If count > 0
    cmdTextInsert += textCommitTrans
    sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
  Endif

  out_obrabotka_eol()

  return Nil

// 25.08.26
function make_okator( db, source )

//  OKATO, C, 2 ; NAME, C, 72 ;

  Local cmdText, table
  local nameRef, nfile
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

  use ( nfile ) new alias okator
  okator->( dbGoTop() )
  do while ! okator->( Eof() )
    mOKATO := Hb_Translate( okator->okato, 'RU866', 'UTF8'  )
    mNAME := Hb_Translate( okator->name, 'RU866', 'UTF8'  )

    count++
    cmdTextInsert += 'INSERT INTO okator( okato, name ) VALUES(' ;
      + "'" + AllTrim( mOKATO ) + "'," ;
      + "'" + AllTrim( mNAME ) + "');"
    If count == COMMIT_COUNT
      cmdTextInsert += textCommitTrans
      sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
      count := 0
      cmdTextInsert := textBeginTrans
    Endif

    okator->( dbSkip() )
  enddo
  okator->( dbCloseArea() )
  If count > 0
    cmdTextInsert += textCommitTrans
    sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
  Endif

  out_obrabotka_eol()

  return Nil

// 27.08.26
Function make_okatos( db, source )

//    OKATO, C, 11; NAME, C, 72; FL_VIBOR, N,  2; FL_ZAGOL, N, 2; TIP, N, 2; SELO, N, 2; FL_N, N, 2;
/*
SELECT okato
FROM okatos
GROUP BY okato
HAVING COUNT(okato) > 1;
*/
  Local cmdText, table
  local nameRef, nfile
  local nameView, nError
  local mOKATO, mNAME, mFL_VIBOR, mFL_ZAGOL, mTIP, mSELO, mFL_N
  Local count := 0, cmdTextInsert := textBeginTrans

  cmdText := 'CREATE TABLE okatos( okato TEXT(11), name TEXT, fl_vibor INTEGER, fl_zagol INTEGER, tip INTEGER, selo INTEGER, fl_n INTEGER, PRIMARY KEY ( okato ) )'
//  cmdText := 'CREATE TABLE okatos( okato TEXT(11), name TEXT, fl_vibor INTEGER, fl_zagol INTEGER, tip INTEGER, selo INTEGER, fl_n INTEGER )'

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
  use ( nfile ) new alias okatos
  okatos->( dbGoTop() )
  do while ! okatos->( Eof() )
    mOKATO := Hb_Translate( okatos->okato, 'RU866', 'UTF8'  )
    mNAME := Hb_Translate( okatos->name, 'RU866', 'UTF8'  )
    mFL_VIBOR := okatos->fl_vibor
    mFL_ZAGOL := okatos->fl_zagol
    mTIP := okatos->tip
    mSELO := okatos->selo
    mFL_N := okatos->fl_n

    count++
    cmdTextInsert += 'INSERT INTO okatos( okato, name, fl_vibor, fl_zagol, tip, selo, fl_n ) VALUES(' ;
      + "'" + AllTrim( mOKATO ) + "'," ;
      + "'" + AllTrim( mNAME ) + "'," ;
      + AllTrim( Str( mFL_VIBOR ) ) + "," ;
      + AllTrim( Str( mFL_ZAGOL ) ) + "," ;
      + AllTrim( Str( mTIP ) ) + "," ;
      + AllTrim( Str( mSELO ) ) + "," ;
      + AllTrim( Str( mFL_N ) ) + ");"
    If count == COMMIT_COUNT
      cmdTextInsert += textCommitTrans
      nError := sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
      if nError != SQLITE_OK
        OutErr( cErrorMsg( nError, .f. ) + hb_eol() )
      endif
      count := 0
      cmdTextInsert := textBeginTrans
    Endif

    okatos->( dbSkip() )
  enddo
  okatos->( dbCloseArea() )
  If count > 0
    cmdTextInsert += textCommitTrans
    nError := sqlite3_exec( db, cmdTextInsert, , .t., 'RU866' )
    if nError != SQLITE_OK
      OutErr( cErrorMsg( nError, .f. ) + hb_eol() )
    endif
  Endif

  nameView := 'okatos8'
  If sqlite3_exec( db, 'DROP VIEW if EXISTS ' + nameView ) == SQLITE_OK
    OutStd( 'DROP VIEW ' + nameView + ' - Ok' + hb_eol() )
  Endif
  cmdText := "CREATE VIEW " + nameView + " AS SELECT okato, name, fl_vibor, fl_zagol, tip, selo, fl_n FROM okatos WHERE okato LIKE '18%';"
  If ( nError := sqlite3_exec( db, cmdText ) ) == SQLITE_OK
    OutStd( 'CREATE VIEW ' + nameView + ' - Ok' + hb_eol() )
  Else
    OutErr( cErrorMsg( nError, .f. ) + hb_eol() )
//    OutErr( 'CREATE VIEW ' + nameView + ' - False' + hb_eol() )
//    Return Nil
  Endif

  out_obrabotka_eol()

  return nil

FUNCTION cErrorMsg( nError, lShortMsg )

   hb_default( @lShortMsg, .T. )

   RETURN iif( lShortMsg, hb_sqlite3_errstr_short( nError ), sqlite3_errstr( nError ) )
