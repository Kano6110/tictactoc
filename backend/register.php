<?php
include 'db.php';
$data = json_decode(file_get_contents("php://input"), true);

$username = $data['username'];
$email = $data['email'];
$password = $data['password'];

// Check fields
if($username == "" || $email == "" || $password == ""){
    echo json_encode(['status' => 'failed', 'message' => 'All fields are required']);
    exit;
}

// Hash password
$hashedPassword = password_hash($password, PASSWORD_DEFAULT);

// Prepare statement
$stmt = $conn->prepare("INSERT INTO users(username, email, password) VALUES (?, ?, ?)");
if(!$stmt){
    echo json_encode(['status' => 'failed', 'message' => 'Prepare failed: ' . $conn->error]);
    exit;
}

// Bind parameters and execute
$stmt->bind_param("sss", $username, $email, $hashedPassword);

if($stmt->execute()){
    echo json_encode(['status' => 'success', 'message' => 'Registration successful']);
} else {
    echo json_encode(['status' => 'failed', 'message' => 'Execute failed: ' . $stmt->error]);
}

$stmt->close();
$conn->close();
?>
