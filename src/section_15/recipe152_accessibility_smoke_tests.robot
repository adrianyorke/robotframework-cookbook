*** Settings ***
Documentation     CONTEXT:
...               Catch accessibility regressions in a signup form before release.
...               DISCUSSION:
...               A keyboard walkthrough checks that users can complete the form, not just find it.
...               A separate axe-core scan checks machine-detectable WCAG A/AA rules, including text contrast.
...               A clean scan is not WCAG certification; review focus visibility and try a screen reader too.
...               From the repository root, install the Browser library and the local axe engine:
...               | pip install robotframework-browser==20.6.0
...               | rfbrowser init chromium
...               | npm install --no-save --no-package-lock axe-core@4.11.0
...               | robot src/section_15/recipe152_accessibility_smoke_tests.robot
...               The fixture and engine stay local; no website, CDN or account is needed when running.
Metadata          Recipe    ${recipe}
Metadata          Level    ${level}
Metadata          Category    ${category}
Library           OperatingSystem
Library           Browser
Suite Setup       New Browser    chromium
Suite Teardown    Close Browser
Test Setup        Open Signup Form
Test Tags         py3.11    py3.12    py3.13    py3.14


*** Variables ***
${recipe}         Recipe 15.2 Accessibility Smoke Tests
${level}          Intermediate
${category}       External Library: Browser
${fixture}        ${CURDIR}/../../data/newsletter_signup.html
${axe_js}         ${CURDIR}/../../node_modules/axe-core/axe.min.js


*** Test Cases ***
A Keyboard User Can Subscribe
    [Documentation]    Find the main landmark and named controls, then subscribe without using a mouse.
    Get Element Count    role=main    ==    1
    Keyboard Key    press    Tab
    Get Element States    role=textbox[name="Email address"]    contains    focused
    Keyboard Input    type    reader@example.org
    Keyboard Key    press    Tab
    Get Element States    role=button[name="Subscribe"]    contains    focused
    Keyboard Key    press    Enter
    Get Text    role=status    ==    Subscribed

Scan The Form For WCAG Violations
    [Documentation]    Report each failed axe rule with its affected elements as CSS selectors.
    [Tags]    no-ci-testing
    File Should Exist    ${axe_js}
    ...    Install axe-core as described in this recipe, or pass --variable axe_js:<path>.
    ${source}=    Get File    ${axe_js}
    Evaluate JavaScript    ${None}
    ...    source => {
    ...    const script = document.createElement("script");
    ...    script.textContent = source;
    ...    document.head.append(script);
    ...    }
    ...    arg=${source}
    ${violations}=    Evaluate JavaScript    ${None}
    ...    async () => {
    ...    const {violations} = await axe.run(document, {
    ...    runOnly: {type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22a", "wcag22aa"]}
    ...    });
    ...    return violations.map(v => ({rule: v.id, targets: v.nodes.map(n => n.target)}));
    ...    }
    Should Be Empty    ${violations}


*** Keywords ***
Open Signup Form
    [Documentation]    Start each test with fresh focus; convert the fixture path to a cross-platform file URL.
    ${url}=    Evaluate    pathlib.Path($fixture).resolve().as_uri()    modules=pathlib
    New Page    ${url}
