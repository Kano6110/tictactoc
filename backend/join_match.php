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

// Find a waiting match where player_x is not the current user
$stmt = $conn->prepare("SELECT id, player_x FROM matches WHERE status='waiting' AND player_x != ? LIMIT 1");
$stmt->bind_param("i", $user_id);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows == 0) {
    echo json_encode(['status'=>'failed','message'=>'No available matches to join']);
    exit;
}

$match = $result->fetch_assoc();
$match_id = $match['id'];

// Update match: set player_o to current user and change status to playing
$stmt = $conn->prepare("UPDATE matches SET player_o=?, status='playing' WHERE id=?");
$stmt->bind_param("ii", $user_id, $match_id);

if ($stmt->execute()) {
    echo json_encode([
        'status' => 'success',
        'match_id' => $match_id,
        'role' => 'O'
    ]);
} else {
    echo json_encode(['status'=>'failed','message'=>'Failed to join match: '.$stmt->error]);
}

$stmt->close();
$conn->close();
