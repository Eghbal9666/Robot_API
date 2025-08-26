*** Settings ***
Library    RequestsLibrary
Library    Collections

*** Variables ***
${BASE_URL}=    https://restful-booker.herokuapp.com
&{Headers}=    Content-Type=application/json



*** Test Cases ***
Get Booking Ids
    [Documentation]    gives all reservasion's Id informations
    [Tags]    getIds
    ${End_Point}=    Set Variable    /booking
    Create Session    GetIds    ${BASE_URL}    verify=${True}
    ${response}=     get on Session     GetIds     ${End_Point} 
    Status Should Be    200
    #Log To Console    ${response.json()}
    #Log To Console    ${response.headers}
    Log To Console    ${response.headers}[Server]
    Log To Console    ${response.headers}[Content-Length]
    Log To Console    ${response.headers}[X-Powered-By] 
    Log To Console    ${response.headers}[Via]
    ${contet_Type}=    Set Variable    ${response.headers}[Content-Type]
    Should Be Equal     application/json; charset=utf-8     ${contet_Type}

Create Booking        
        [Documentation]    Creates a new booking in the API
        [Tags]    createbooking
        ${End_Point}=    Set Variable    /booking
        ${DicBooking}=    Create Dictionary    checkin=2023-09-06    checkout=2024-09-30
        ${BodyDic}=    Create Dictionary    firstname=bouneh    lastname=ghajar    totalprice=2000    depositpaid=True    bookingdates=${DicBooking}    additionalneeds=WIFI

        Create Session    CreateBooking    ${BASE_URL}    ${Headers}     verify=${True}
        ${response}=    POST On Session    CreateBooking    ${End_Point}    json=${BodyDic}
        Status Should Be    200
        #Log To Console    ${response.json()} 
        ${ID}=    Set Variable    ${response.json()}[bookingid]
        Set Suite Variable    ${ID}  
        Log To Console    BOOKING_ID:${ID}                    

        ${firstname}=    Set Variable    ${response.json()}[booking][firstname]
        Log To Console    FIRST_NAME:${firstname}
   
        ${checkout}=    Set Variable    ${response.json()}[booking][bookingdates][checkout]
        Log To Console    CHECKOUT:${checkout}

        # Dictionaries Should Be Equal    ${response.json()}    ${BodyDic}

       ${FIRST_NAME}=    Set Variable    ${response.json()}[booking][firstname]
       ${LAST_NAME}=    Set Variable     ${response.json()}[booking][lastname]
       ${TOTAL_PRICE}=    Set Variable      ${response.json()}[booking][totalprice]
       ${DEPOSIT_PAID}=    Set Variable      ${response.json()}[booking][depositpaid]
       ${ADDITIONALneeds}=    Set Variable    ${response.json()}[booking][additionalneeds]
       ${CHECKIN}=    Set Variable    ${response.json()}[booking][bookingdates][checkin]
       ${CHECKOUT}=    Set Variable    ${response.json()}[booking][bookingdates][checkout]


       Should Be Equal     ${FIRST_NAME}    ${BodyDic}[firstname]
       Should Be Equal     ${LAST_NAME}     ${BodyDic}[lastname]
       #${int_dic_total}=    Convert To Integer    ${BodyDic}[totalprice]
       Should Be Equal As Integers     ${TOTAL_PRICE}      ${BodyDic}[totalprice]
       ${bln_dic_depo}=    Convert To Boolean    ${BodyDic}[depositpaid]  
       Should Be Equal     ${DEPOSIT_PAID}        ${bln_dic_depo}                 
       Should Be Equal     ${ADDITIONALneeds}    ${BodyDic}[additionalneeds]
       Should Be Equal     ${CHECKIN}     ${BodyDic}[bookingdates][checkin]
       Should Be Equal     ${CHECKOUT}    ${BodyDic}[bookingdates][checkout]

Get Booking With Id
    [Documentation]    gets any reservasion information with specific id   
    [Tags]    getbooking

   # ${state}=    Run Keyword And Return     Variable Should Not Exist    ${ID}    #اگر ایدی از بالا نیامد داخل ایف را بکاراندازد
    #اگر از بالا ایدی نیامدجواب ایستت فالس می شود ولی ایف با تورو به کار می افتد پس با نات، فالس را به تورو تبدیل می کنیم
    
  #  IF    not ${state}                                    #قبل از تعریف وریبل نمی توانیم برایش شرط بگذاریم "${ID}"=="" 
   #     ${ID}=    Set Variable    20                   #اگر تنها کار بیاندازیم
   # END
    ${End_Point}=    Set Variable     /Booking/${ID}
    Create Session     GetIdInfo    ${BASE_URL}    verify=${True}
    ${response}=    GET On Session    GetIdInfo    ${End_Point}    
    Status Should Be    200
    #Log To Console    ${response.json()}  

UpdateBooking
        [Documentation]     Updates a current booking
        [Setup]    Create Token                  #ستاپ در اینجا جنبه خبری دارد میشه نباشه
        ${End_Point}=    Set Variable    /booking/${ID}
        Set To Dictionary    ${Headers}    Accept=application/json    Cookie=token=${Token}
        ${DicBooking}=    Create Dictionary    checkin=2018-01-01    checkout=2026-01-01 
        ${Body}=    Create Dictionary    firstname=dardood    lastname=doody    totalprice=111    depositpaid=true    bookingdates=${DicBooking}    additionalneeds=Lunch,wifi
       
        Create Session    UpdateBooking    ${BASE_URL}    headers=${Headers}    verify=${True}
        ${response}=    PUT On Session    UpdateBooking    ${End_Point}    json=${Body}
        Status Should Be     200
        #Log To Console    ${response.json()}
  
PartialUpdateBooking
        [Documentation]    Updates a current booking with a partial payload
        ${End_Point}=    Set Variable    /booking/${ID} 
        ${Anew-Token}=    Create And Return Token
        Set To Dictionary    ${Headers}    Accept=application/json    Cookie=token=${Anew-Token}
        ${Body}=    Create Dictionary    firstname=karla    lastname=Berta    additionalneeds=Lunch,wifi,car
        Create Session    PatchBooking    ${BASE_URL}    headers=${Headers}    verify=${True}
        ${res}=    PATCH On Session    PatchBooking    ${End_Point}    json=${Body}
        Status Should Be    200
        #Log To Console    ${res.json()}    
DeleteBooking
        [Documentation]    Deletes a booking from the API
        [Setup]    Create Token
        ${End_Point}=    Set Variable    /booking/${ID}
        Set To Dictionary    ${Headers}    Cookie=token=${Token}
        Create Session    del    ${BASE_URL}    headers=${Headers}    verify=${True}
        ${resp}=    DELETE On Session    del    ${End_Point}       
        Status Should Be    201
      
    
*** Keywords ***
Create Token
    [Documentation]    Token is needed for all post requests so use as a KEY WORD
    ${End_Point}=   Set variable     /auth
    ${BODY}=    Create Dictionary    username=admin    password=password123
    
    Create Session    Token    ${BASE_URL}     headers=${Headers}    verify=${True}
    ${response}=    POST On Session     Token     ${End_Point}     json=${BODY}
    
    Status Should Be    200
    Request Should Be Successful
    ${Token}=     Set Variable    ${response.json()}[token]       #{'token': '3a458cdce809954'}
    Set Suite Variable    ${Token}

Create And Return Token
    [Documentation]    produce a new token and return
    ${End_Point}=   Set variable     /auth
    ${BODY}=    Create Dictionary    username=admin    password=password123
    
    Create Session    Token    ${BASE_URL}     headers=${Headers}    verify=${True}
    ${response}=    POST On Session     Token     ${End_Point}     json=${BODY}
    
    Status Should Be    200
    Request Should Be Successful
    ${Tokenken}=     Set Variable    ${response.json()}[token]       #{'token': '3a458cdce809954'}
    RETURN   ${Tokenken}

   





        