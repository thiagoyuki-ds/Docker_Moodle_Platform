#!/bin/bash
set -e

# Generate Moodle config.php if it doesn't exist
if [ ! -f /var/www/html/config.php ]; then
  cat > /var/www/html/config.php <<EOF
<?php
unset(\$CFG);
global \$CFG;
\$CFG = new stdClass();

\$CFG->dbtype    = 'pgsql';
\$CFG->dblibrary = 'native';
\$CFG->dbhost    = '${MOODLE_DB_HOST:-postgres}';
\$CFG->dbname    = '${MOODLE_DB_NAME:-moodle}';
\$CFG->dbuser    = '${MOODLE_DB_USER:-moodle}';
\$CFG->dbpass    = '${MOODLE_DB_PASSWORD:-moodle_secret}';
\$CFG->prefix    = 'mdl_';
\$CFG->dboptions = array(
    'dbpersist' => 0,
    'dbport'    => '${MOODLE_DB_PORT:-5432}',
    'dbsocket'  => '',
);

\$CFG->wwwroot   = '${MOODLE_WWW_ROOT:-http://localhost:8080}';
\$CFG->dataroot  = '/var/www/moodledata';
\$CFG->admin     = 'admin';
\$CFG->dirroot   = '/var/www/html/public';

\$CFG->directorypermissions = 0777;

require_once('/var/www/html/public/lib/setup.php');
EOF
  chown www-data:www-data /var/www/html/config.php
fi

exec "$@"
