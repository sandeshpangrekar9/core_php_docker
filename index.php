<?php

$host = 'mysql';
$username = 'sandesh_mysql';
$password = 'Sandesh@123';
$database = 'test_db';
$port = 3306;

$conn = mysqli_connect($host, $username, $password, $database, $port);

if (!$conn) {
    die('Connection failed: ' . mysqli_connect_error());
}

echo 'MySQL connected successfully!';

?>