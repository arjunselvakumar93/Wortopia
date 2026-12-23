extends SceneTree

# Native-only reachability probe. Never teleport or persist a save.
const World = preload("res://scripts/WorldLearning.gd")
var game
var seen := {}

func _initialize():
    run.call_deferred()

func run():
    game = load("res://scenes/adventure.tscn").instantiate()
    root.add_child(game)
    await process_frame
    await process_frame
    await physics_frame
    game.set_process(false)
    game.screen = "play"
    var areas = {
        "apartment_learning":[140,9,39,25], "bakery_learning":[188,7,31,19],
        "supermarket":[232,9,39,25], "railway_learning":[276,7,35,21]
    }
    for id in World.TOWN_INTERIORS:
        var spec = World.TOWN_INTERIORS[id]
        var cols = 5 if spec.count <= 25 else 7
        areas[id] = [spec.center.x,7,maxf(24,cols*3.1+4),maxf(18,ceilf(float(spec.count)/cols)*3.1+5)]
    for id in areas:
        probe(id,areas[id])
    var missing = []
    for obj in game.vocabulary_objects:
        if not seen.has(obj.object_id):
            missing.append([obj.object_id,obj.location_id,obj.entry.display_german,obj.global_position])
    print("ACCESS unique=",seen.size()," total=",game.vocabulary_objects.size()," missing=",missing)
    quit(0 if seen.size()==535 and missing.is_empty() else 1)

func probe(id,area):
    game.room = id
    var transform_at = Transform3D.IDENTITY
    var initial = Vector2i(0,area[1]*2)
    var queue = [initial]
    var visited = {}
    visited[initial] = true
    var first = seen.size()
    var cursor = 0
    while cursor < queue.size():
        var cell = queue[cursor]
        cursor += 1
        transform_at.origin = Vector3(area[0]+cell.x*0.5,0.01,cell.y*0.5)
        game.player.position = transform_at.origin
        game._process(0.0)
        if game.focused_vocabulary:
            seen[game.focused_vocabulary.object_id] = true
        for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
            var dest = cell+direction
            if abs(dest.x)>=area[2] or abs(dest.y)>=area[3] or visited.has(dest): continue
            if game.player.test_move(transform_at,Vector3(direction.x*0.5,0,direction.y*0.5)): continue
            visited[dest] = true
            queue.append(dest)
    print("ACCESS ",id," cells=",cursor," objects=",seen.size()-first)
