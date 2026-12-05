# GET setup/dictionary/event_types
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists
jsonpath "$[*].type" exists
jsonpath "$[*].module" exists

# GET sorted setup/dictionary/event_types ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/event_types DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with type filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types?type=zzzhurlzzz
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with module filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types?module=zzzhurlzzz
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/event_types?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/event_types
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/event_types
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/event_types
HTTP 405
