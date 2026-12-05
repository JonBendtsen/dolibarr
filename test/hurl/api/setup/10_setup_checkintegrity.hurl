# GET setup/checkintegrity - target is a required parameter
GET http://{{hostnport}}/api/index.php/setup/checkintegrity
HTTP 400

# GET setup/checkintegrity with local signature file.
# On a dev checkout without install/filelist-<version>.xml this returns
# 500 "XmlNotFound"; with a signature file present it returns 200 with
# resultcode/resultcomment/expectedchecksum/currentchecksum/out.
GET http://{{hostnport}}/api/index.php/setup/checkintegrity?target=local
HTTP 500

# GET setup/checkintegrity with URL not starting with http(s)
GET http://{{hostnport}}/api/index.php/setup/checkintegrity?target=ftp://example.com/filelist.xml
HTTP 500

# GET setup/checkintegrity with URL not ending in .xml
GET http://{{hostnport}}/api/index.php/setup/checkintegrity?target=http://example.com/filelist.txt
HTTP 500

# GET setup/checkintegrity with unreachable signature URL
GET http://{{hostnport}}/api/index.php/setup/checkintegrity?target=http://invalid.invalid/filelist.xml
HTTP 500

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/checkintegrity
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/checkintegrity
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/checkintegrity
HTTP 405
