# GET setup/dictionary/public_holiday
# Note: getListOfPublicHolidays requires the holiday, lire right;
# the API user of this test setup lacks it, so every call returns
# 403 Access denied before any SQL is run
GET http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday
HTTP 403
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 403

# GET sorted - same 403 (permission check precedes all SQL)
GET http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday?sortfield=code&sortorder=ASC
HTTP 403

# GET with limit and page - same 403
GET http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday?limit=1&page=0
HTTP 403

# GET with fk_country filter - same 403
GET http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday?fk_country=99999999
HTTP 403

# GET with active=0 - same 403
GET http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday?active=0
HTTP 403

# GET with lang - same 403
GET http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday?lang=en_US
HTTP 403

# GET with invalid sqlfilters - same 403; permission check runs
# before sqlfilters validation, so no 400 here
GET http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday?sqlfilters=invalidfilter
HTTP 403

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/public_holiday
HTTP 405
