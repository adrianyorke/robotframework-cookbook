*** Settings ***
Documentation    CONTEXT:
...              An order test needs a user, their account, and an order that belongs to that account.
...              DISCUSSION:
...              Build the three dictionaries in memory. Each factory accepts the parent ID instead of
...              guessing which user or account to link. Faker generates the variable fields; the profile
...              supplies a reserved email domain and currency. No accounts are created outside the test.
...              Select a profile with --variable factory_env:staging (the default is test).
...              Install the external library with: pip install robotframework-faker
...              SEE ALSO:
...              https://github.com/adrianyorke/robotframework-cookbook/issues/211
Metadata         Recipe    ${recipe}
Metadata         Level    ${level}
Metadata         Category    ${category}

Library          Collections
Library          FakerLibrary

Test Tags        py3.11    py3.12    py3.13    py3.14


*** Variables ***
${recipe}             Recipe 17.2 Working With Test Data Factories
${level}              Intermediate
${category}           External Library: FakerLibrary
${factory_env}        test
&{test_profile}       email_domain=example.test    currency=EUR
&{staging_profile}    email_domain=staging.example.test    currency=USD
&{profiles}           test=${test_profile}    staging=${staging_profile}


*** Test Cases ***
Create Related Records For The Selected Environment
    [Documentation]    Choose fixture defaults once and pass the generated IDs down the chain.
    ${profile} =    Get From Dictionary    ${profiles}    ${factory_env}
    ${user} =    Make User    ${profile}[email_domain]
    ${account} =    Make Account    ${user}[id]    ${profile}[currency]
    ${order} =    Make Order    ${account}[id]

    Should Not Be Empty    ${user}[name]
    Should End With    ${user}[email]    @${profile}[email_domain]
    Should Be Equal    ${account}[user_id]    ${user}[id]
    Should Be Equal    ${account}[currency]    ${profile}[currency]
    Should Be Equal    ${order}[account_id]    ${account}[id]
    Should Be True    1 <= ${order}[quantity] <= 5

Override Account Currency Without Changing The User
    [Documentation]    Build a second account for the same user with a different currency.
    ${user} =    Make User    ${test_profile}[email_domain]
    ${euro_account} =    Make Account    ${user}[id]    ${test_profile}[currency]
    ${dollar_account} =    Make Account    ${user}[id]    ${staging_profile}[currency]

    Should Be Equal    ${euro_account}[currency]    EUR
    Should Be Equal    ${dollar_account}[currency]    USD
    Should Be Equal    ${euro_account}[user_id]    ${dollar_account}[user_id]


*** Keywords ***
Make User
    [Documentation]    Build a user using the caller's fixture domain.
    [Arguments]    ${email_domain}
    ${id} =    FakerLibrary.Uuid4
    ${name} =    FakerLibrary.Name
    ${login} =    FakerLibrary.User Name
    VAR    &{user} =    id=${id}    name=${name}    email=${login}@${email_domain}
    RETURN    ${user}

Make Account
    [Documentation]    Link an account to an existing fixture user.
    [Arguments]    ${user_id}    ${currency}
    ${id} =    FakerLibrary.Uuid4
    VAR    &{account} =    id=${id}    user_id=${user_id}    currency=${currency}
    RETURN    ${account}

Make Order
    [Documentation]    Link an order to the given account and generate a small positive quantity.
    [Arguments]    ${account_id}
    ${id} =    FakerLibrary.Uuid4
    ${quantity} =    FakerLibrary.Random Int    ${1}    ${5}
    VAR    &{order} =    id=${id}    account_id=${account_id}    quantity=${quantity}
    RETURN    ${order}
