<?php
include 'db.php';

$match_id = $_GET['match_id'];

// Get match info
$stmt = $conn->prepare("SELECT * FROM matches WHERE id=?");
$stmt->bind_param("i", $match_id);
$stmt->execute();
$match = $stmt->get_result()->fetch_assoc();

if(!$match){
    echo json_encode(['status'=>'failed','message'=>'Match not found']);
    exit;
}

// Get player X info
$stmtX = $conn->prepare("SELECT username, wins, losses, draws FROM users WHERE id=?");
$stmtX->bind_param("i", $match['player_x']);
$stmtX->execute();
$playerX = $stmtX->get_result()->fetch_assoc();

// Get player O info
$playerO = null;
if ($match['player_o']) {
    $stmtO = $conn->prepare("SELECT username, wins, losses, draws FROM users WHERE id=?");
    $stmtO->bind_param("i", $match['player_o']);
    $stmtO->execute();
    $playerO = $stmtO->get_result()->fetch_assoc();
}

// Return JSON
echo json_encode([
    'moves' => $match['moves'] ?? '',
    'current_turn' => $match['current_turn'] ?? 'X',
    'status' => $match['status'] ?? 'waiting',
    'winner' => $match['winner'] ?? '',
    'username_x' => $playerX['username'],
    'wins_x' => $playerX['wins'],
    'losses_x' => $playerX['losses'],
    'draws_x' => $playerX['draws'],
    'username_o' => $playerO ? $playerO['username'] : null,
    'wins_o' => $playerO ? $playerO['wins'] : 0,
    'losses_o' => $playerO ? $playerO['losses'] : 0,
    'draws_o' => $playerO ? $playerO['draws'] : 0
]);
?>
