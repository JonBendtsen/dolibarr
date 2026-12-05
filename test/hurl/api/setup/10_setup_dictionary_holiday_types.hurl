# GET setup/dictionary/holiday_types
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists
jsonpath "$[*].delay" exists

# GET sorted setup/dictionary/holiday_types ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types?sortfield=sortorder&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/holiday_types DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types?sortfield=sortorder&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with fk_country filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types?fk_country=99999999
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with lang
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types?lang=en_US
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/holiday_types
HTTP 405
