<?php

// Compose passes these values to the PHP container from the project .env file.
$host = getenv('DB_HOST') ?: 'mysql';
$username = getenv('DB_USER') ?: 'sandesh_mysql';
$password = getenv('DB_PASSWORD') ?: 'Sandesh@123';
$database = getenv('DB_DATABASE') ?: 'test_db';
$port = getenv('DB_PORT') ?: 3306;

$conn = mysqli_connect($host, $username, $password, $database, (int) $port);

if (!$conn) {
    die('Connection failed: ' . mysqli_connect_error());
}

echo 'MySQL connected successfully!';

?>