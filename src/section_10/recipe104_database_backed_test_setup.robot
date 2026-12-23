*** Settings ***
Documentation    CONTEXT:
...              You want each test to start with known data and clean up its database afterward.
...              DISCUSSION:
...              The test setup seeds a SQLite database in a fresh temporary directory.
...              Reopening the database verifies that an update survived the first connection.
...              The test teardown closes connections and removes the fixture, even if a test fails.
...              This recipe has the following external dependency:
...              $ pip install -U robotframework-databaselibrary

Library          OperatingSystem
Library          DatabaseLibrary

Test Setup       Seed Book Inventory
Test Teardown    Remove Database Fixture

Test Tags        py3.11    py3.12    py3.13    py3.14


*** Variables ***
${recipe}      Recipe 10.4 Database-Backed Test Setup
${level}       Advanced
${category}    External Library: DatabaseLibrary


*** Test Cases ***
Inventory Update Persists Across Connections
    [Tags]    smoke
    Check Row Count    SELECT id FROM books WHERE id = 1 AND quantity = 2    ==    1
    Execute SQL String    UPDATE books SET quantity = 3 WHERE id = 1
    Disconnect From Database
    Connect To Database    sqlite3    database=${database}
    Check Row Count    SELECT id FROM books WHERE id = 1 AND quantity = 3    ==    1


*** Keywords ***
Seed Book Inventory
    VAR    ${fixture_dir}    ${NONE}    scope=TEST
    ${directory}    Evaluate    tempfile.mkdtemp(prefix="rf-cookbook-")    modules=tempfile
    VAR    ${fixture_dir}    ${directory}    scope=TEST
    ${database_path}    Join Path    ${fixture_dir}    books.db
    VAR    ${database}    ${database_path}    scope=TEST
    Connect To Database    sqlite3    database=${database}
    Execute SQL String    CREATE TABLE books (id INTEGER PRIMARY KEY, quantity INTEGER NOT NULL)
    Execute SQL String    INSERT INTO books (id, quantity) VALUES (1, 2)

Remove Database Fixture
    TRY
        Disconnect From All Databases
    FINALLY
        IF    $fixture_dir is not None
            Remove Directory    ${fixture_dir}    recursive=${TRUE}
        END
    END
