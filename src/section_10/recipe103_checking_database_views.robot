*** Settings ***
Documentation     CONTEXT:
...               You want to find every SQLite view that can no longer be queried.
...               DISCUSSION:
...               Recipe 10.2 checks one known view. Here we read the view names from
...               the SQLite catalog and try each one, even after a query fails.
...               LIMIT 1 is SQLite's equivalent of SELECT TOP 1 in SQL Server:
...               it queries each view for up to one row.
...               A view that returns no rows is still valid.
...               Each test uses its own in-memory database.
...               This recipe has the following external dependency:
...               $ pip install -U robotframework-databaselibrary
Library           Collections
Library           String
Library           DatabaseLibrary
Test Tags         py3.11    py3.12    py3.13    py3.14
Test Setup        Create Example Views
Test Teardown     Disconnect From All Databases

*** Variables ***
${recipe}         Recipe 10.3 Checking Database Views
${level}          Advanced
${category}       External Library: DatabaseLibrary

*** Test Cases ***
Valid Views Can Return No Rows
    [Tags]    smoke
    Check Row Count    SELECT * FROM "out of stock"    ==    0
    ${broken} =    Find Broken Views
    Should Be Empty    ${broken}

List All Broken Views
    Execute SQL String    CREATE VIEW discontinued AS SELECT * FROM old_books
    Execute SQL String    CREATE VIEW suppliers AS SELECT supplier FROM books
    ${broken} =    Find Broken Views
    ${expected} =    Create List    discontinued    suppliers
    Lists Should Be Equal    ${broken}    ${expected}

*** Keywords ***
Create Example Views
    Connect To Database    sqlite3    database=:memory:
    Execute SQL String    CREATE TABLE books (title TEXT, quantity INTEGER)
    Execute SQL String    INSERT INTO books VALUES ('The Example', 2)
    Execute SQL String    CREATE VIEW available AS SELECT title FROM books WHERE quantity > 0
    Execute SQL String    CREATE VIEW "out of stock" AS SELECT title FROM books WHERE quantity = 0

Find Broken Views
    ${views} =    Query    SELECT name FROM sqlite_master WHERE type = 'view' ORDER BY name
    ${broken} =    Create List
    FOR    ${row}    IN    @{views}
        ${name} =    Replace String    ${row}[0]    "    ""
        ${ok} =    Run Keyword And Return Status    Query    SELECT * FROM "${name}" LIMIT 1
        IF    not ${ok}
            Append To List    ${broken}    ${row}[0]
        END
    END
    RETURN    ${broken}
