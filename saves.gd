extends RefCounted
var path="user://smoke-v1"
func read_slot(file):
	if not FileAccess.file_exists(file): return {}
	var f=FileAccess.open(file,FileAccess.READ)
	if not f: return {}
	var checksum=f.get_line()
	var body=f.get_buffer(f.get_length()-f.get_position()).get_string_from_utf8()
	if checksum!=body.sha256_text(): return {}
	var data=JSON.parse_string(body)
	return data if data is Dictionary and data.get("version")==1 and data.has("money") else {}
func read():
	var data=read_slot(path)
	if data.is_empty(): data=read_slot(path+".bak")
	return data
func write(data):
	var body=JSON.stringify(data)
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	f.store_string(body.sha256_text()+"\n"+body)
	f.close()
	if read_slot(path+".tmp").is_empty(): return false
	var dir=DirAccess.open("user://")
	if not read_slot(path).is_empty():
		if dir.rename(path,path+".bak")!=OK: return false
	return dir.rename(path+".tmp",path)==OK
