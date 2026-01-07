<?php
include 'db.php';

// Get user_id from POST data
$data = json_decode(file_get_contents("php://input"), true);
$user_id = $data['user_id'] ?? null;
$match_id = $data['match_id'];
$position = $data['position'];

if (!$user_id){
    echo json_encode(['status'=>'failed','message'=>'Missing user_id']);
    exit;
}

// Convert position 0-8 to row,col (optional)
$row = intdiv($position, 3);
$col = $position % 3;

// Fetch match
$stmt = $conn->prepare("SELECT * FROM matches WHERE id=?");
$stmt->bind_param("i", $match_id);
$stmt->execute();
$result = $stmt->get_result()->fetch_assoc();

if (!$result || $result['status'] != 'playing'){
    echo json_encode(['status'=>'failed','message'=>'Invalid match']);
    exit;
}

// Determine role
if ($result['player_x'] == $user_id) {
    $role = 'X';
} elseif ($result['player_o'] == $user_id) {
    $role = 'O';
} else {
    echo json_encode(['status'=>'failed','message'=>'You are not part of this match']);
    exit;
}

if ($result['current_turn'] !== $role){
    echo json_encode(['status'=>'failed','message'=>'Not your turn']);
    exit;
}

// Build moves array
$moves = !empty($result['moves']) ? explode(";", $result['moves']) : [];
$newMove = $role . $position;

if (in_array($newMove, $moves)){
    echo json_encode(['status'=>'failed','message'=>'Invalid move']);
    exit;
}

$moves[] = $newMove;
$newMoves = implode(";", $moves);
$nextTurn = ($role == 'X') ? 'O' : 'X';

// Update moves and turn
$stmt = $conn->prepare("UPDATE matches SET moves=?, current_turn=? WHERE id=?");
$stmt->bind_param("ssi", $newMoves, $nextTurn, $match_id);
$stmt->execute();

// Check winner
function checkWinner($moves){
    $board = array_fill(0, 9, '');
    foreach ($moves as $m){
        $player = $m[0];
        $pos = intval(substr($m, 1));
        $board[$pos] = $player;
    }

    $winPatterns = [
        [0,1,2],[3,4,5],[6,7,8],
        [0,3,6],[1,4,7],[2,5,8],
        [0,4,8],[2,4,6]
    ];

    foreach($winPatterns as $pattern){
        if ($board[$pattern[0]] != '' &&
            $board[$pattern[0]] == $board[$pattern[1]] &&
            $board[$pattern[0]] == $board[$pattern[2]]){
            return $board[$pattern[0]];
        }
    }

    if (!in_array('', $board)) return 'Draw';
    return null;
}

$winner = checkWinner($moves);
if ($winner){
    // Update match status
    $stmt = $conn->prepare("UPDATE matches SET status='finished', winner=? WHERE id=?");
    $stmt->bind_param("si", $winner, $match_id);
    $stmt->execute();

    // Update user stats
    $playerX = $result['player_x'];
    $playerO = $result['player_o'];
    if ($winner == 'Draw'){
        $conn->query("UPDATE users SET draws = draws + 1 WHERE id IN ($playerX,$playerO)");
    } elseif ($winner == 'X'){
        $conn->query("UPDATE users SET wins = wins + 1 WHERE id = $playerX");
        $conn->query("UPDATE users SET losses = losses + 1 WHERE id = $playerO");
    } else { // O wins
        $conn->query("UPDATE users SET wins = wins + 1 WHERE id = $playerO");
        $conn->query("UPDATE users SET losses = losses + 1 WHERE id = $playerX");
    }

    echo json_encode([
        'status' => 'finished',
        'winner' => $winner,
        'moves' => $newMoves
    ]);
    exit;
}

// Normal move response
echo json_encode([
    'status' => 'success',
    'your_role' => $role,
    'next_turn' => $nextTurn,
    'moves' => $newMoves
]);
?>
