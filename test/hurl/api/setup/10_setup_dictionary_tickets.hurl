# GET setup/dictionary/ticket_categories
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists

# GET sorted setup/dictionary/ticket_categories ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/ticket_categories DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories?sqlfilters=invalidfilter
HTTP 400

# GET setup/dictionary/ticket_severities
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_severities
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists

# GET sorted setup/dictionary/ticket_severities ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_severities?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/ticket_severities DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_severities?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_severities?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_severities?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_severities?sqlfilters=invalidfilter
HTTP 400

# GET setup/dictionary/ticket_types
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_types
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists

# GET sorted setup/dictionary/ticket_types ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_types?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/ticket_types DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_types?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_types?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_types?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_types?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoints only support GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories
{}
HTTP 405

# PUT - method not allowed, endpoints only support GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/ticket_severities
{}
HTTP 405

# DELETE - method not allowed, endpoints only support GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/ticket_types
HTTP 405

# GET setup/dictionary/ticket_* DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/setup/dictionary/ticket_categories
DOLAPIENTITY: 1
HTTP 200
