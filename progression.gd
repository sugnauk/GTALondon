extends RefCounted
# Standing is permanent. Rivals only interfere during the current contract.
const ENEMIES=[3,4,1,0,1,2]
const TITLES=["Stranger","Runner","Associate","Partner","Inner circle"]
func rank(rep):
	return TITLES[mini(4,int(rep/3))]
func offers(game):
	var list=[]
	var rng=RandomNumberGenerator.new()
	rng.seed=int(game.clock/180)+int(game.s.earned/500)
	var stops=["Market","Crown","Arches","Brixton","Neon","Park","Cabs","Motors","Quay","Wharf","Hotel","Manor"]
	for i in 6:
		var f=game.db.factions[i]
		var tier=mini(4,int(game.s.rep[i]/3))
		var route=[f[2]]
		var candidates=stops.duplicate()
		candidates.erase(route[0])
		for j in rng.randi_range(1,2)+int(tier/2): route.append(candidates.pop_at(rng.randi_range(0,candidates.size()-1)))
		var mode=["Courier","Contraband","Recovery","Stolen goods","Investigate","Delivery"][i]
		var stars=0 if i==5 else rng.randi_range(1,mini(5,2+tier))
		var pay=(1000+stars*300+300*tier)*route.size()*(tier+1)
		list.append([f[1]+" • "+mode+" / "+route.back(),i,route,pay,0,stars,mode,-1,route.size()*73])
	return list
