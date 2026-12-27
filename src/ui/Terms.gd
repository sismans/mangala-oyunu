extends RefCounted

# Sadece tam sözcükleri çevir. "taşırsın" gibi fiiller değişmemeli.
const WORDS={
	"hazine":"kale","hazinede":"kalede","hazinen":"kalen","hazinende":"kalende",
	"hazinene":"kalene","hazinesine":"kalesine","hazinesini":"kalesini",
	"hazineyi":"kaleyi","Hazineden":"Kaleden","Hazinenden":"Kalenden",
	"kuyu":"yurt","kuyuda":"yurtta","kuyudaki":"yurttaki","kuyudan":"yurttan",
	"kuyular":"yurtlar","kuyulardan":"yurtlardan","kuyuna":"yurduna","kuyunu":"yurdunu",
	"kuyunun":"yurdun","kuyusuna":"yurduna","kuyusundaki":"yurdundaki",
	"kuyusundan":"yurdundan","kuyusunu":"yurdunu","kuyuya":"yurda","kuyuyu":"yurdu",
	"kuyuların":"yurtların","kuyuları":"yurtları","Kuyuların":"Yurtların",
	"taş":"yeniçeri","Taş":"Yeniçeri","taşla":"yeniçeriyle","taşlar":"yeniçeriler",
	"taşların":"yeniçerilerin","taşlı":"yeniçerili","taşı":"yeniçeriyi",
	"taşın":"yeniçerin","taşınla":"yeniçerinle","taşını":"yeniçerini",
	"taşının":"yeniçerinin","Taşları":"Yeniçerileri","taşları":"yeniçerileri",
	"taşlarınla":"yeniçerilerinle"
}
var words=RegEx.new()

func _init():
	words.compile("\\p{L}+")

func translate(message:String) -> String:
	message=message.replace("Son taşın düştüğü","Son yeniçerinin düştüğü").replace("son taşın düştüğü","son yeniçerinin düştüğü")
	message=message.replace("48 taşın","48 yeniçerinin").replace("Sağdaki büyük gözde","Sağdaki kalede")
	message=message.replace("Küçük gözlere kuyu denir.","Her çadır bir yurttur.").replace("4 taşın","4 yeniçerinin")
	message=message.replace("taşın yerini","yeniçerinin yerini").replace("taşın gideceği","yeniçerinin gideceği")
	message=message.replace("4 taşı yine","4 yeniçeriyi yine")
	var matches=words.search_all(message)
	matches.reverse()
	for found in matches:
		var token=found.get_string()
		if WORDS.has(token):
			message=message.left(found.get_start())+WORDS[token]+message.substr(found.get_end())
	return message
