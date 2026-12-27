extends RefCounted

# Her örnek gerçek bir kural motoru hamlesidir. İkinci örnek ilkini sürdürür.
const LESSONS=[3,4,6,7,12]
const TITLES=[
	"Sağdaki hazinene taş topla",
	"Sıra kimde?",
	"Çift yaparsan hepsini alırsın",
	"Boş kuyuya düşersen karşıya bak",
	"Önce bitir, kalanları al"
]
const BEFORE=[
	"Alt sıra senin. Parlayan kuyuya bir kez tıkla.",
	"Son taşın hazinene girdiği için bir kez daha sen oynuyorsun.",
	"Sağ üstte 3 taş var. Son taşın oraya giderse 4 olur.",
	"Son taşın boş kuyuna gidecek. Tam karşısında 3 taş var.",
	"Alt sırada tek taşın kaldı. Onu hazinene gönder."
]
const AFTER=[
	"Son taşın hazinene girdi. Bir kez daha oynayabilirsin!",
	"Bu kez son taşın hazinene girmedi. Rakip üst sıradan sola doğru oynadı.",
	"3 + 1 = 4. Çift olduğu için 4 taşı da aldın.",
	"Karşıdaki 3 taş ve senin son taşın. Toplam 4 taş kazandın.",
	"Senin sıran önce boşaldı. Kalan 6 taşı da alıp 26–22 kazandın!"
]

var step=-1
var showing=false

func active():
	return step>=0

func last():
	return step==LESSONS.size()-1
