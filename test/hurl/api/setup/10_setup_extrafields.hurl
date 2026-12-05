# GET setup/extrafields - list
GET http://{{hostnport}}/api/index.php/setup/extrafields
HTTP 200

# GET sorted setup/extrafields ASC
GET http://{{hostnport}}/api/index.php/setup/extrafields?sortfield=t.pos&sortorder=ASC
HTTP 200

# GET reverse sorted setup/extrafields DESC
GET http://{{hostnport}}/api/index.php/setup/extrafields?sortfield=t.pos&sortorder=DESC
HTTP 200

# GET setup/extrafields filtered on elementtype (mapped: thirdparty -> societe)
GET http://{{hostnport}}/api/index.php/setup/extrafields?elementtype=thirdparty
HTTP 200

# GET setup/extrafields with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/extrafields?sqlfilters=invalidfilter
HTTP 400

# GET setup/extrafields/societe/hurl_test_attr before creation - not found
GET http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
HTTP 404

# POST without label - mandatory field absent
POST http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
{"type":"varchar","size":"255"}
HTTP 400

# POST create temporary extrafield for the test
POST http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
{"label":"Hurl test attribute","type":"varchar","size":"255","pos":"100","list":"1","alwayseditable":"1"}
HTTP 200

# POST duplicate extrafield - already exists
POST http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
{"label":"Hurl test attribute","type":"varchar","size":"255","pos":"100","list":"1","alwayseditable":"1"}
HTTP 409

# GET setup/extrafields/societe/hurl_test_attr after creation
GET http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
HTTP 200
[Asserts]
jsonpath "$.societe.hurl_test_attr.label" == "Hurl test attribute"
jsonpath "$.societe.hurl_test_attr.type" == "varchar"

# PUT update the temporary extrafield
PUT http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
{"label":"Hurl test attribute updated","type":"varchar","size":"255","pos":"100","list":"1","alwayseditable":"1"}
HTTP 200

# GET setup/extrafields/societe/hurl_test_attr after update
GET http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
HTTP 200
[Asserts]
jsonpath "$.societe.hurl_test_attr.label" == "Hurl test attribute updated"

# PUT unknown attrname - not found
PUT http://{{hostnport}}/api/index.php/setup/extrafields/societe/no_such_attr_hurl
{"label":"x"}
HTTP 404

# DELETE cleanup of the temporary extrafield
DELETE http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
HTTP 200

# DELETE again - already gone
DELETE http://{{hostnport}}/api/index.php/setup/extrafields/societe/hurl_test_attr
HTTP 404
