# GET emailtemplates
GET http://{{hostnport}}/api/index.php/emailtemplates
HTTP 200

# GET sorted emailtemplates
GET http://{{hostnport}}/api/index.php/emailtemplates?sortfield=e.rowid&sortorder=ASC
HTTP 200

# GET sorted emailtemplates
GET http://{{hostnport}}/api/index.php/emailtemplates?sortfield=e.rowid&sortorder=DESC
HTTP 200

# GET with limit and page
GET http://{{hostnport}}/api/index.php/emailtemplates?limit=100&page=1
HTTP 200

# GET with fk_user
GET http://{{hostnport}}/api/index.php/emailtemplates?fk_user=0
HTTP 200

# GET with properties=id%2Cstatus
GET http://{{hostnport}}/api/index.php/emailtemplates?properties=id%2Cstatus
HTTP 200

# GET with pagination_data=false
GET http://{{hostnport}}/api/index.php/emailtemplates?pagination_data=false
HTTP 200

# GET with pagination_data=true
GET http://{{hostnport}}/api/index.php/emailtemplates?pagination_data=true
HTTP 200
[Asserts]
jsonpath "$.data" exists
jsonpath "$.pagination.total" >= 0
jsonpath "$.pagination.page" >= 0
jsonpath "$.pagination.page_count" >= 0
jsonpath "$.pagination.limit" == 100

# GET with valid sqlfilters
GET http://{{hostnport}}/api/index.php/emailtemplates?sqlfilters=(e.active%3A%3D%3A1)
HTTP 200

# GET with invalid sqlfilters syntax (caught by forgeSQLFromUniversalSearchCriteria)
GET http://{{hostnport}}/api/index.php/emailtemplates?sqlfilters=notavalidfilterexpression
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Error when validating parameter sqlfilters"

# GET with syntactically valid sqlfilters referencing an unknown column
# passes validation but fails at database level -> 503 (see bug report
# BUG-emailtemplates-sqlfilters-unknown-column-503.md, ideally should be 400)
GET http://{{hostnport}}/api/index.php/emailtemplates?sqlfilters=(e.invalidcolumn%3A%3D%3A1)
HTTP 503
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 503
jsonpath "$.error.message" contains "Error when retrieve email template list"

# GET with count=1
GET http://{{hostnport}}/api/index.php/emailtemplates?count=1
HTTP 200
[Asserts]
jsonpath "$.count" exists
jsonpath "$.count" >= 0

# GET emailtemplates with ID 0 - which should not exist
GET http://{{hostnport}}/api/index.php/emailtemplates/0
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "id=0 and label are empty"

# POST {}
POST http://{{hostnport}}/api/index.php/emailtemplates
{}
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "label field missing"

# POST topic required
POST http://{{hostnport}}/api/index.php/emailtemplates
{ "id" : 42, "label" : "automatic test using 10_emailtemplates.hurl"}
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "topic field missing"

# POST type_template field required
POST http://{{hostnport}}/api/index.php/emailtemplates
{ "id" : 42, "label" : "automatic test using 10_emailtemplates.hurl", "topic" : "automatic test using 10_emailtemplates.hurl" }
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "type_template field missing"

# POST No id in post request data
POST http://{{hostnport}}/api/index.php/emailtemplates
{ "id" : 42, "label" : "automatic test using 10_emailtemplates.hurl", "topic" : "automatic test using 10_emailtemplates.hurl", "type_template" : "all" }
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Creating with id field is forbidden"

# POST No tms in post request data
POST http://{{hostnport}}/api/index.php/emailtemplates
{ "tms" : 42, "label" : "automatic test using 10_emailtemplates.hurl", "topic" : "automatic test using 10_emailtemplates.hurl", "type_template" : "all" }
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Creating with tms field is forbidden"

# DELETE
DELETE http://{{hostnport}}/api/index.php/emailtemplates/
HTTP 405

# DELETE emailtemplates with ID 0 - which should not exist
DELETE http://{{hostnport}}/api/index.php/emailtemplates/0
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Email Template with id 0 not found"

# PUT
PUT http://{{hostnport}}/api/index.php/emailtemplates/
{}
HTTP 405

# PUT emailtemplates with ID 0 - which should not exist
PUT http://{{hostnport}}/api/index.php/emailtemplates/0
{}
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "email template with id=0 not found"

# GET emailtemplates DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/emailtemplates
DOLAPIENTITY: 1
HTTP 200

# GET emailtemplates DOLAPIENTITY: 2
GET http://{{hostnport}}/api/index.php/emailtemplates
DOLAPIENTITY: 2
HTTP 403
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 403

# GET id of first element
GET http://{{hostnport}}/api/index.php/emailtemplates?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$[0].id" exists
[Captures]
template-id: jsonpath "$[0]['id']"

# GET by id of the captured element
GET http://{{hostnport}}/api/index.php/emailtemplates/{{ template-id }}
HTTP 200
[Asserts]
jsonpath "$.id" exists

# PUT with an id
PUT http://{{hostnport}}/api/index.php/emailtemplates/{{ template-id }}
{ "id" : 42, "label" : "automatic test using 10_emailtemplates.hurl", "topic" : "automatic test using 10_emailtemplates.hurl", "type_template" : "all" }
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Updating with id field is forbidden"

# PUT with an datec
PUT http://{{hostnport}}/api/index.php/emailtemplates/{{ template-id }}
{ "datec" : 42, "label" : "automatic test using 10_emailtemplates.hurl", "topic" : "automatic test using 10_emailtemplates.hurl", "type_template" : "all" }
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Updating with datec field is forbidden"

# GET nonexisting emailtemplates id - huge id which should not exist
GET http://{{hostnport}}/api/index.php/emailtemplates/999999999
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Email template with id=999999999 not found"

# PUT nonexisting emailtemplates id - huge id which should not exist
PUT http://{{hostnport}}/api/index.php/emailtemplates/999999999
{ "label" : "automatic test using 10_emailtemplates.hurl", "topic" : "automatic test using 10_emailtemplates.hurl", "type_template" : "all" }
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "email template with id=999999999 not found"

# DELETE nonexisting emailtemplates id - huge id which should not exist
DELETE http://{{hostnport}}/api/index.php/emailtemplates/999999999
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Email Template with id 999999999 not found"

# GET nonexisting emailtemplates label
GET http://{{hostnport}}/api/index.php/emailtemplates/label/nonexistingemailtemplatelabel12345
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Email template with label nonexistingemailtemplatelabel12345 not found"

# PUT nonexisting emailtemplates label
PUT http://{{hostnport}}/api/index.php/emailtemplates/label/nonexistingemailtemplatelabel12345
{ "label" : "automatic test using 10_emailtemplates.hurl", "topic" : "automatic test using 10_emailtemplates.hurl", "type_template" : "all" }
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "email template not found"

# DELETE nonexisting emailtemplates label
DELETE http://{{hostnport}}/api/index.php/emailtemplates/label/nonexistingemailtemplatelabel12345
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Email Template with label nonexistingemailtemplatelabel12345 not found"
