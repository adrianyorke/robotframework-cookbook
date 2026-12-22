*** Settings ***
Documentation    CONTEXT:
...              You want to validate that the HTTP responses returned by an API meet an expected contract.
...              DISCUSSION:
...              This recipe demonstrates how to use the keywords from the RequestsLibrary together with the
...              Python 'requests' library to validate the status code, response headers and JSON content of an
...              HTTP response.
...              A negative test case is also demonstrated by requesting a user that does not exist.
...              This recipe has the following external dependencies:
...              $ pip install -U requests
...              $ pip install -U robotframework-requests
...              SEE ALSO:
...              https://github.com/adrianyorke/robotframework-cookbook/issues/208
Library          Collections
Library          RequestsLibrary
Test Tags        py3.11    py3.12    py3.13

*** Variables ***
${recipe}         Recipe 9.5 Working With API Contract Testing
${level}          Intermediate
${category}       External Library: RequestsLibrary

*** Test Cases ***
Validate Github User Response Contract
    Create Session    github    https://api.github.com
    ${response} =    GET On Session    github    /users/adrianyorke    expected_status=any
    Should Be Equal As Strings    ${response.status_code}    200
    ${content_type} =    Evaluate    $response.headers['Content-Type']
    Should Be Equal As Strings    ${content_type}    application/json; charset=utf-8
    ${user} =    Evaluate    $response.json()
    Dictionary Should Contain Value    ${user}    adrianyorke
    Dictionary Should Contain Value    ${user}    Adrian Yorke
    Dictionary Should Not Contain Value    ${user}    The Black Knight

Validate Unknown Github User Response Contract
    Create Session    github    https://api.github.com
    ${response} =    GET On Session    github    /users/adrianyorke-does-not-exist    expected_status=any
    Should Be Equal As Strings    ${response.status_code}    404
