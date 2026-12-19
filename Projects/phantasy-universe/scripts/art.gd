class_name Art
## Завантажує графіку. Картинка з assets/local/ має пріоритет над однойменною з assets/.
## Тека assets/local/ не потрапляє в git.


## Повертає null, якщо картинки немає в жодній теці.
static func texture(file: String) -> Texture2D:
	for folder: String in ["res://assets/local/", "res://assets/"]:
		var path := "%s%s.png" % [folder, file]
		if ResourceLoader.exists(path):
			return load(path)
	return null
