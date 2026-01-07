<?php
include 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

$username = $data['username'] ?? '';
$password = $data['password'] ?? '';

if (!$username || !$password) {
    echo json_encode(['status' => 'failed', 'message' => 'Username and password required']);
    exit;
}

// Check if user exists
$stmt = $conn->prepare("SELECT * FROM users WHERE username = ?");
$stmt->bind_param("s", $username);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows == 0) {
    echo json_encode(['status' => 'failed', 'message' => 'User not found']);
    exit;
}

$user = $result->fetch_assoc();

// Verify password
if (!password_verify($password, $user['password'])) {
    echo json_encode(['status' => 'failed', 'message' => 'Invalid credentials']);
    exit;
}

// Return user info (including ID) to Flutter
echo json_encode([
    "status" => "success",
    "user" => [
        "id" => $user['id'],
        "username" => $user['username'],
        "wins" => $user['wins'],
        "losses" => $user['losses'],
        "draws" => $user['draws']
    ]
]);

$stmt->close();
$conn->close();
