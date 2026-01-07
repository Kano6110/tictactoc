<?php
error_reporting(0);
ini_set('display_errors', 0);
include 'db.php';

$data = json_decode(file_get_contents("php://input"), true);
$user_id = $data['user_id'] ?? null;

if (!$user_id) {
    echo json_encode(['status'=>'failed','message'=>'User ID missing']);
    exit;
}

// Check if user is already in an unfinished match
$stmt = $conn->prepare("SELECT id FROM matches WHERE (player_x=? OR player_o=?) AND status != 'finished'");
$stmt->bind_param("ii", $user_id, $user_id);
$stmt->execute();
$result = $stmt->get_result();
if ($result->num_rows > 0) {
    echo json_encode(['status'=>'failed','message'=>'You are already in a match']);
    exit;
}

// Insert new match (only player_x, leave player_o NULL)
$stmt = $conn->prepare("INSERT INTO matches (player_x, status) VALUES (?, 'waiting')");
$stmt->bind_param("i", $user_id);

if ($stmt->execute()) {
    echo json_encode([
        'status' => 'success',
        'match_id' => $conn->insert_id,
        'role' => 'X'
    ]);
} else {
    echo json_encode(['status' => 'failed', 'message' => 'Failed to create match: '.$stmt->error]);
}

$stmt->close();
$conn->close();
