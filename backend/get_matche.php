<?php
include 'db.php';

$match_id = $_GET['match_id'];

$stmt=$conn->prepare("SELECT moves,current_turn,status FROM matches WHERE id=?");
$stmt->bind_param("i", $match_id);
$stmt->execute();
$result = $stmt->get_result()->fetch_assoc();
echo json_encode($result);
?>