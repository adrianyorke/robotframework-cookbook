*** Settings ***
Documentation     CONTEXT:
...               You want Chrome to download PDFs instead of opening its built-in viewer.
...               DISCUSSION:
...               Install with: pip install robotframework-seleniumlibrary
...               This example inspects the options offline. To use them, import SeleniumLibrary
...               and pass the returned object to Open Browser before navigating to the PDF:
...               | ${options}= | Create PDF Download Options | ${OUTPUT DIR}${/}downloads |
...               | Open Browser | about:blank | chrome | options=${options} |
...               For Selenium Grid, add remote_url=${grid url} to Open Browser. The absolute
...               download path must be writable on the browser host, not the test runner.
...               Use Robot booleans so the preferences become JSON booleans, not strings.
Metadata          Recipe    ${recipe}
Metadata          Level    ${level}
Metadata          Category    ${category}
Library           OperatingSystem
Test Tags         py3.11    py3.12    py3.13    py3.14


*** Variables ***
${recipe}         Recipe 13.2 Chrome PDF Downloads
${level}          Intermediate
${category}       External Library: SeleniumLibrary


*** Test Cases ***
Chrome Sends PDF Download Preferences To The Driver
    [Documentation]    Check the capabilities without starting Chrome or contacting a Grid.
    ${directory}=    Normalize Path    ${OUTPUT DIR}${/}PDF downloads
    ${options}=    Create PDF Download Options    ${directory}
    ${capabilities}=    Call Method    ${options}    to_capabilities
    VAR    ${prefs}=    ${capabilities}[goog:chromeOptions][prefs]
    Should Be Equal    ${prefs}[download.default_directory]    ${directory}
    Should Be Equal    ${prefs}[download.prompt_for_download]    ${False}
    Should Be Equal    ${prefs}[plugins.always_open_pdf_externally]    ${True}


*** Keywords ***
Create PDF Download Options
    [Documentation]    Build ChromeOptions for an absolute directory on the Chrome host.
    [Arguments]    ${directory}
    VAR    &{preferences}=
    ...    download.default_directory=${directory}
    ...    download.prompt_for_download=${False}
    ...    plugins.always_open_pdf_externally=${True}
    ${options}=    Evaluate    selenium.webdriver.ChromeOptions()    modules=selenium.webdriver
    Call Method    ${options}    add_experimental_option    prefs    ${preferences}
    RETURN    ${options}
