extends RefCounted

const START=[4,4,4,4,4,4,0, 4,4,4,4,4,4,0]
# Bölüm, başlık, tek eylem, konum, kaynak, sonuç, gerekçe
const STEPS=[
	[0,"Oyunun amacı","Sağdaki hazinene tıkla.",START,6,"Burası senin. Oyunun sonunda 48 taşın 25’i sendeyse kazanırsın.","Sağdaki büyük gözde rakibinden daha çok taş toplamaya çalış."],
	[0,"Hangi sıra senin?","Alt sıradaki altı kuyudan birine tıkla.",START,0,"Doğru! Sıra sendeyken sadece alt sıradaki dolu kuyulardan oynarsın.","Küçük gözlere kuyu denir. Altı senin, üstü rakibin."],
	[1,"İlk hamlen","Sol alttaki kuyuya tıkla.",START,0,"İlk kuyuda 1 taş kaldı. Yanındaki üç kuyuda artık 5’er taş var.","Kuyuya bir kez tıkla. İlk taş burada kalır, diğerleri sağa gider."],
	[2,"Bir hamle daha kazan","Alt sırada soldan 4. kuyuya tıkla.",START,3,"Son taş hazinene girdi. Bir taş kazandın ve yeniden oynayacaksın!","Yeni örnek. Bu kuyudaki 4 taşı yine başladığın yerden dağıtacağız."],
	[2,"Sıra nasıl değişir?","Aynı tahtada soldan 2. kuyuya tıkla.",[],1,"Son taşın küçük kuyuda kaldı. Rakip de üst sırada sola doğru oynadı.","Bir önceki hamlede sıra sende kaldı. Bu kez rakibin hamlesini de izle."],
	[3,"Üst sıraya geç","Sağ uçtaki 3 taşı dağıt.",[3,4,4,4,4,3,4, 2,4,4,4,4,4,0],5,"2 + 1 = 3. Sayı tek olduğu için üstteki taşlar yerinde kaldı.","Hazinenden sonra sağ üstteki rakip kuyusuna geçersin. Orada 2 taş var."],
	[3,"Çift yap ve al","Sağ uçtaki 3 taşı tekrar dağıt.",[3,4,4,4,4,3,3, 3,4,4,4,4,4,0],5,"3 + 1 = 4. Çift yaptığın 4 taşı ve yolda hazinene bıraktığın 1 taşı kazandın.","Bu örnekte sağ üstte 3 taş var. Son taşın rakibin kuyusunu çift yaparsa hepsini alırsın."],
	[4,"Boş kuyudan kazan","Soldan 2. kuyudaki 3 taşı dağıt.",[4,3,4,0,4,4,4, 4,4,3,4,4,4,2],1,"Son taşın boş yere düştü. Onu ve tam karşısındaki 3 taşı aldın.","Son taşın kendi boş kuyuna gelecek. Tam üstünde 3 taş var."],
	[4,"Karşısı da boşsa","Soldan 2. kuyuyu tekrar dene.",[4,3,4,0,4,4,4, 4,4,0,4,4,4,5],1,"Karşıda taş yoksa hiçbir şey almazsın. Son taşın orada kalır.","Bu kez hem son taşın gideceği yer hem de karşısı boş."],
	[5,"Tek taş nasıl gider?","Soldan 2. kuyudaki tek taşı ilerlet.",[4,1,0,4,4,4,4, 4,4,4,6,4,4,1],1,"Tek taş sağdaki boş yere gitti. Karşıdaki 6 taşla birlikte 7 taş kazandın.","Bir tek taş varsa onu aldığın yere bırakmazsın. Doğrudan bir sağa taşırsın."],
	[5,"Tek taşla tekrar","Sağ uçtaki tek taşı oyna.",[4,1,2,4,4,1,6, 4,4,4,4,4,4,2],5,"Tek taşın hazinene girdi. Başka taşların da kaldığı için tekrar oynarsın.","Bu kez tek taşın sağında hazinen var."],
	[5,"Tam tur","Sağdaki 14 taşı dağıt.",[2,2,2,2,2,14,0, 4,4,4,4,4,4,0],5,"Soldaki hazineyi atladın. Son taş başladığın kuyuya geri döndü.","Üst sırada sola ilerle. Rakibin soldaki hazinesine hiç taş bırakma."],
	[6,"Seti bitir","Sağdaki son taşını hazinene gönder.",[0,0,0,0,0,1,19, 2,1,0,2,0,1,22],5,"19 + 1 + 6 = 26. Seti 26–22 kazandın! Beşli seride galibiyet 1, beraberlik yarım puandır.","Kendi sıran önce boşalırsa üstte kalan 6 taş da senin olur."],
	[6,"Rakibi bitirmek","Sağdaki 3 taşla üst sırayı boşalt.",[0,2,0,0,0,3,20, 3,0,0,0,0,0,20],5,"Üst sıra önce boşaldı. Kalan 3 taşı rakip aldı. Sen yine de 25–23 kazandın.","Rakibin son kuyusunu çift yapacaksın. Önce kimin sırası boşalırsa kalanları o alır."],
	[7,"Sıra sende kalsın","Son taşını hazinene düşüren kuyuyu bul.",[3,2,5,2,4,4,4, 3,4,4,3,4,4,2],2,"Beşinci taş hazinende. Yeniden oynayabilirsin.","İlk taşı da say. Bu kez kuyuyu sen seç."],
	[7,"Çift yap","Rakibin bir kuyusundan 6 taş kazan.",[1,3,2,2,4,2,6, 5,4,4,3,4,4,4],4,"5 + 1 = 6. Altısını da aldın!","Son taşının üst sırada nereye düşeceğini düşün."],
	[7,"Boş kuyu","Tek hamlede 8 taş kazan.",[4,2,3,2,0,4,4, 3,7,4,4,4,4,3],2,"Karşıdaki 7 taş ve son taşınla toplam 8 taş aldın. Maça hazırsın!","Alt sıradaki boş yerleri incele."]
]
const EXAM=14
