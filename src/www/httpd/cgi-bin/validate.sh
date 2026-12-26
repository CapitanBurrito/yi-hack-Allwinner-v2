#!/bin/sh

validateFile()
{
    case $1 in
        *[\'!\"@\#\$%\&^*\(\),:\;]* )
            return 1;;
        *)
            return 0;;
    esac
}

validateBaseName()
{
    if [ "${1::1}" == "." ]; then
        return 1
    fi
    case $1 in
        *[\/\'!\"@\#\$%\&^*\(\),:\;]* )
            return 1;;
        *)
            return 0;;
    esac
}

validateDir()
{
    case $1 in
        *[\'!\"@\#\$%^*\(\)_+.,:\;]* )
            return 1;;
        *)
            return 0;;
    esac
}

validateLang()
{
    if [ "${#1}" != "5" ]; then
        return 1
    else
        RES=$(echo ${1} | sed -E 's/[a-zA-Z-]//g')
        if [ -z "$RES" ]; then
            return 0
        else
            return 1
        fi
    fi
}

# Integer and float with . or ,
validateNumber(){
    case $1 in
        ''|*[!0-9.,\-]* )
            return 1;;
        * )
            return 0;;
    esac
}

# Only chars, ditigs and some special chars: '_' '-' ' '
validateString()
{
    case $1 in
        *[\'!\"@\#\$%\&^*\(\).,:\;]* )
            return 1;;
        *)
            return 0;;
    esac
}

validateQueryString()
{
    case $1 in
        *[\'!\"@\#\$%^*\(\),:\;]* )
            return 1;;
        *)
            return 0;;
    esac
}

validateKey()
{
    case $1 in
        *[\|\\\/\'!\"@\#\$%\&^*\(\).,:\;{}=?]* )
            return 1;;
        *)
            return 0;;
    esac
}

# CSRF protection. Browsers send Origin and/or Referer: they must name this
# camera. Other clients (curl, home automation) send neither and are accepted.
sameSite()
{
    SRC="${HTTP_ORIGIN:-$HTTP_REFERER}"
    if [ -z "$SRC" ]; then
        return 0
    fi
    SRC="${SRC#*://}"
    SRC="${SRC%%/*}"
    [ -n "$SRC" ] && { [ "$SRC" == "$HTTP_HOST" ] || [ "$SRC" == "$HTTP_X_FORWARDED_HOST" ]; }
}

denyRequest()
{
    # busybox httpd forwards a CGI response that starts with "HTTP" as is
    printf "HTTP/1.0 403 Forbidden\r\n"
    printf "Content-type: application/json\r\n\r\n"
    printf "{\n\"error\":\"true\"\n}"
    exit
}

requireSameSite()
{
    sameSite || denyRequest
}

# For the actions that delete or reconfigure: a link or an image of another
# site can send a GET without Origin and Referer, but not a POST
requirePost()
{
    [ "$REQUEST_METHOD" == "POST" ] || denyRequest
    requireSameSite
}
