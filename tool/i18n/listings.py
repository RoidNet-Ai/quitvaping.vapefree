"""Store listing texts for TR, ES, DE, FR. Run: python3 tool/i18n/listings.py
Writes store/{title,short,full,whats_new}_xx.txt and store/ios_listing_xx.md."""
import os
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
S=R+'/store/'
L={}
L['tr']=dict(
 title='Vape Bırakma: Sayaç ve Birikim',
 short='Vape bırakma uygulaması: sayaç, tasarruf ve kriz SOS ile vapesiz günler',
 hook='🚫 Vape Bırakma: Sayaç ve Birikim - Vape Bırakmak Gün Gün Kolay',
 intro='Vape bırakmak mı istiyorsun? Bu vape bırakma uygulaması, vapesiz her günü canlı sayaçta gösterir, biriken paranı büyütür ve canın çektiğinde sana rehberli bir kriz SOS ekranı sunar. Vape bırakma, elektronik sigarayı bırakma ve nikotini bırakma yolculuğunu kendi hızında yürüt.',
 top=['Canlı vapesiz sayaç: bıraktığından beri gün, saat ve saniye','Biriken para sayacı: vape bırakınca cebinde ne kalıyor, gör','Kriz SOS: istek anında nefes egzersizi, ipuçları ve geri sayım','Sağlık aşamaları: vape bırakma yolculuğun için nazik bir zaman çizelgesi','İstatistik ve rozetler: seri, direnilen istekler ve tetikleyiciler'],
 secs=[
 ('⏱️','Vape Bırakma Sayacı ve Vape Takibi','Vape bırakma yolculuğu küçük zaferlerden oluşur. Vape takip aracımız her günü gözle görülür ilerlemeye çevirir. Bırakma zamanını bir kez gir, vapesiz sayaç canlı çalışsın. Kaydın mı oldu? Dürüstçe kaydet ve devam et, çünkü vape bırakmak bir sınav değil, bir yoldur.',['Seri ve en iyi seri ile vape takibi','Kaçınılan nefes ve biriken para, canlı güncellenir']),
 ('🆘','Kriz SOS: Canın Çektiğinde Vapeyi Bırak','Vape bırakırken en zor kısım istektir. Kriz SOS\'a dokun ve birkaç dakika nefes dairesini izle. Hızlı ipuçları, bırakma nedenin ve şimdiye kadar biriktirdiğin parayı gör. İsteklerin çoğu geçer. Yendiğin her istek vapesiz kalmayı kolaylaştırır.',['İsteği yatıştıran rehberli nefes','O anda vapeyi bırakmana yardım eden basit alternatifler','Vape bırakma nedenin her zaman bir dokunuş uzakta','İstekleri günlüğe yaz, stres ve kahve gibi tetikleyicileri bul']),
 ('💚','Nikotini Bırakma İçin Sağlık Aşamaları','Vapeyi ve nikotini bıraktıktan sonra birçok kişi günler ve haftalar içinde daha rahat nefes alma ve daha iyi uyku gibi küçük değişiklikler fark eder. Sağlık aşamalarımız, insanların sık bildirdiklerine dair genel bilgi verir. Herkes farklıdır ve bu uygulama tıbbi tavsiye değildir. Nikotini bırakmak için desteğe ihtiyacın varsa bir doktora ya da ALO 171 Sigara Bırakma Danışma Hattı\'na başvur.',['İlk saatlerden aylara kadar zaman çizelgesi','Bırakma planının her aşaması için motivasyon']),
 ('💰','Vape Bırakırken Para Biriktir','Vape hızla pahalıya gelir. Tek kullanımlık, pod ya da likit için ne harcadığını gir, para birimini seç; vape takip aracı her gün, hafta ve ay ne kadar biriktirdiğini gösterir. Biriken parayı büyürken görmek devam etmek için güçlü bir nedendir.',['Tek kullanımlık, pod ve likit ile çalışır','Birikim ve kaçınılan nefes ana ekranında']),
 ('🔒','Gizli ve Sana Göre','Vape bırakma verilerin telefonunda kalır. Başlamak için hesap gerekmez. Türkçe, İngilizce, Arapça, İspanyolca, Almanca ve Fransızca arasından seç; açık ya da koyu tema ve nazik hatırlatmalar kullan.',['Altı dil, Arapça için tam sağdan sola desteği','Günlük hatırlatma, birikim hedefi ve yardım hattı bilgileri','Açık ve koyu tema','Vape bırakmak için kayıt gerekmez']),
 ('🎯','Bu Vape Bırakma Uygulaması Kimin İçin','Tek kullanımlık, pod ya da mod kullanıyor olsan da, bugün bırakmak ya da önce azaltmak istesen de, bu elektronik sigara bırakma uygulaması seni olduğun yerden karşılar.',[]),
 ('💡','Vapeyi Bırakmak İçin Neden Takip Aracı','Vapeyi bırakanlar çoğu zaman ilerlemeyi görmenin onları devam ettirdiğini söyler. Vape takip aracı serini, birikimini ve isteklerini tek yerde gösterir. Sigara bırakma uygulaması, nikotin günlüğü ya da basit bir vapesiz sayaç olarak kullan.',['Alışkanlığına göre bir planla vapeyi bırak','Nikotini adım adım, kendi hızında bırak','Günlük motivasyonla vapesiz kal']),
 ],
 cta='🚀 Vape Bırakma Yolculuğuna Bugün Başla',
 cta_body='Vape Bırakma: Sayaç ve Tasarruf uygulamasını şimdi indir. Bırakma zamanını belirle, tetikleyicilerini öğren, istekleri yen ve vapesiz her günün tadını çıkar. Vape bırakma sayacın sen başlar başlamaz çalışır.',
 support='Destek ve sorular için: info@roidnet.com',
 disclaimer='Bu uygulama bir kendi kendine yardım aracıdır. Tıbbi tavsiye vermez. Nikotini bırakmak için yardıma ihtiyacın varsa bir doktorla konuş.',
 terms='Kullanım Koşulları: https://roidnet.com/links/app-terms.html',
 new_play='🎉 İlk Sürümümüz\n\n✅ Canlı vape bırakma sayacı ve vape takibi\n⚡ Vapeyi bırakmana yardım eden Kriz SOS\n✨ Biriken para ve sağlık aşamaları\n🛠️ Daha net metin ve renkler\n⭐ Uygulamayı beğendin mi? Puanın büyümemize yardım eder!',
 ios=dict(name='Vape Bırakma Takibi: VapeFree',sub='Kriz SOS, Tasarruf, Seri',
  kw='sigara,nikotin,bırak,elektronik,sayaç,para,biriktir,sağlık,günlük,alışkanlık,pod,puff',
  promo='Vapesiz her günü takip et, birikimini büyürken izle ve canın çektiğinde rehberli nefes sayacıyla atlat. Verilerin telefonunda kalır.',
  new='Sürüm 1.0.0\n- Canlı vape bırakma sayacı ve vape takibi\n- Vapeyi bırakmana yardım eden Kriz SOS\n- Birikim hedefi, sağlık aşamaları ve günlük hatırlatmalar\n- Daha net metin ve renkler\n- Uygulamayı beğendiysen lütfen puanla.',
  head='Vape Bırakma Takibi, vapeyi gün gün bırakmana yardım eder. Canlı vapesiz sayacını, biriken paranı ve serini gör; her isteği rehberli bir nefes ekranıyla atlat.\n\nBırakma zamanını bir kez gir, gerisini takipçi yapsın. Kaydırırsan kaydet ve devam et. En iyi serin asla kaybolmaz.',
  heads=['İLERLEMENİ TAKİP ET','İSTEKLERİ YEN','MOTİVASYONUNU KORU','DESTEK VE GİZLİLİK'],
  items=[['Bıraktığından beri her gün, saat ve saniye için canlı sayaç','Eskiden harcadığına göre biriken para ve kaçınılan nefes','Seri, rozet ve 7 günlük istek grafiği','Paranın ne için olduğunu bilmen için birikim hedefi'],
         ['Kutu nefesi ve geri sayımla Kriz SOS','Hızlı ipuçları ve kendi bırakma nedenin, bir dokunuş uzakta','Stres ya da kahve gibi tetikleyicileri kaydet, örüntülerini gör'],
         ['İlk dakikalardan tam bir yıla sağlık aşamaları (genel bilgi, tıbbi tavsiye değil)','Kontrolü sende olan günlük hatırlatmalar','İlerlemeni arkadaşlarınla paylaş'],
         ['ALO 171 dahil yardım hattı bilgileri ve destek kişisi kısayolu','Vape bırakma verilerin cihazında saklanır','Türkçe, İngilizce, Arapça, İspanyolca, Almanca, Fransızca; açık ve koyu tema']],
  tail='Bu uygulama bir kendi kendine yardım aracıdır. Tıbbi tavsiye vermez. Nikotini bırakmak için yardıma ihtiyacın varsa bir doktorla konuş.'))
L['es']=dict(
 title='Dejar de Vapear: Contador',
 short='App para dejar de vapear: contador, ahorro y SOS ansias para dejar el vapeo',
 hook='🚫 Dejar de Vapear: Contador - Deja de Vapear Día a Día',
 intro='¿Quieres dejar de vapear? Esta app para dejar de vapear te muestra cada día sin vapear en un contador en vivo, hace crecer tu dinero ahorrado y te da un SOS de ansias guiado cuando más lo necesitas. Deja el vapeo, deja de vapear y deja la nicotina a tu ritmo.',
 top=['Contador en vivo sin vapear: días, horas y segundos desde que lo dejaste','Dinero ahorrado: mira lo que conservas al dejar de vapear','SOS ansias: respiración, consejos rápidos y cuenta atrás','Hitos de salud: una cronología amable para tu camino','Datos e insignias: rachas, ganas resistidas y detonantes'],
 secs=[
 ('⏱️','Contador para Dejar de Vapear y Seguimiento Vape','Dejar de vapear se construye con pequeños logros. Nuestro seguimiento convierte cada día en progreso visible. Fija el momento en que lo dejaste una vez y el contador corre en vivo. ¿Has recaído? Anótalo con sinceridad y sigue, porque dejar de vapear es un camino, no un examen.',['Seguimiento vape con rachas y mejor racha','Caladas evitadas y dinero ahorrado, en tiempo real']),
 ('🆘','SOS Ansias: Deja de Vapear Cuando Cuesta','Las ganas son lo más difícil al dejar de vapear. Toca SOS ansias y sigue el círculo de respiración unos minutos. Recibe consejos rápidos, el recordatorio de tu razón para dejar el vapeo y el dinero que ya has ahorrado. La mayoría de las ganas pasan. Cada una que vences facilita seguir sin vapear.',['Respiración guiada para calmar las ganas de vapear','Cambios sencillos para dejar de vapear en el momento','Tu razón para dejar de vapear, siempre a un toque','Anota tus ganas y descubre detonantes como el estrés o el café']),
 ('💚','Hitos de Salud para Dejar la Nicotina','Al dejar de vapear y dejar la nicotina, mucha gente nota pequeños cambios en días y semanas, como respirar mejor o dormir mejor. Nuestros hitos dan información general sobre lo que suele contarse. Cada persona es distinta y esta app no es consejo médico. Habla con un médico si necesitas apoyo para dejar la nicotina.',['Cronología desde las primeras horas hasta meses sin vapear','Motivación para cada etapa de tu plan para dejar de vapear']),
 ('💰','Ahorra Dinero Mientras Dejas de Vapear','Vapear sale caro. Indica lo que gastas en desechables, pods o e-líquido, elige tu moneda y el seguimiento te muestra cuánto ahorras cada día, semana y mes. Ver crecer el ahorro es un gran motivo para seguir sin vapear.',['Funciona con desechables, pods y e-líquido','Ahorro y caladas evitadas en tu pantalla de inicio']),
 ('🔒','Privada y Hecha para Ti','Tus datos para dejar de vapear se quedan en tu teléfono. No necesitas cuenta para empezar. Elige entre español, inglés, árabe, turco, alemán y francés, con tema claro u oscuro y recordatorios amables.',['Seis idiomas, con soporte completo de derecha a izquierda para árabe','Recordatorio diario, meta de ahorro y datos de líneas de ayuda','Tema claro y oscuro','Sin registro para dejar de vapear']),
 ('🎯','Para Quién Es Esta App para Dejar de Vapear','Uses desechables, pods o mods, y quieras dejar de vapear hoy o reducir primero, esta app para dejar el cigarrillo electrónico te acompaña donde estés.',[]),
 ('💡','Por Qué Usar un Seguimiento para Dejar de Vapear','Quien deja de vapear suele decir que ver el progreso ayuda a seguir. El seguimiento vape muestra tu racha, tu ahorro y tus ganas en un solo lugar. Úsalo como app para dejar de fumar, diario de nicotina o simple contador sin vapear.',['Deja de vapear con un plan según tu hábito','Deja la nicotina paso a paso, a tu ritmo','Sigue sin vapear con motivación diaria']),
 ],
 cta='🚀 Empieza Hoy a Dejar de Vapear',
 cta_body='Descarga Dejar de Vapear: Contador ahora. Fija cuándo lo dejaste, conoce tus detonantes, vence las ganas y disfruta cada día sin vapear. Tu contador empieza cuando tú empiezas.',
 support='Soporte y consultas: info@roidnet.com',
 disclaimer='Esta app es una herramienta de autoayuda. No ofrece consejo médico. Habla con un médico si necesitas ayuda para dejar la nicotina.',
 terms='Condiciones de uso: https://roidnet.com/links/app-terms.html',
 new_play='🎉 Nuestra Primera Versión\n\n✅ Contador en vivo para dejar de vapear y seguimiento vape\n⚡ SOS ansias para ayudarte a dejar de vapear\n✨ Dinero ahorrado e hitos de salud\n🛠️ Texto y colores más claros\n⭐ ¿Te gusta la app? ¡Tu valoración nos ayuda a crecer!',
 ios=dict(name='Dejar de Vapear: VapeFree',sub='SOS ansias, ahorro y rachas',
  kw='vape,puff,nicotina,fumar,cigarrillo,electrónico,contador,dinero,salud,diario,hábito,pod,desechable',
  promo='Sigue cada día sin vapear, mira crecer tu ahorro y supera las ganas con un temporizador de respiración guiada. Tus datos se quedan en tu teléfono.',
  new='Versión 1.0.0\n- Contador en vivo para dejar de vapear y seguimiento vape\n- SOS ansias para ayudarte a dejar de vapear\n- Meta de ahorro, hitos de salud y recordatorios diarios\n- Texto y colores más claros\n- Si te gusta la app, valórala, por favor.',
  head='Dejar de Vapear te ayuda a dejar de vapear día a día. Mira tu contador en vivo sin vapear, tu dinero ahorrado y tu racha, y supera cada impulso con una pantalla de respiración guiada.\n\nFija el momento en que lo dejaste una vez y el seguimiento hace el resto. Si recaes, anótalo y sigue. Tu mejor racha nunca se pierde.',
  heads=['SIGUE TU PROGRESO','VENCE LAS GANAS','MANTÉN LA MOTIVACIÓN','APOYO Y PRIVACIDAD'],
  items=[['Contador en vivo de cada día, hora y segundo desde que dejaste de vapear','Dinero ahorrado y caladas evitadas según lo que gastabas','Rachas, insignias y gráfico de ganas de 7 días','Una meta de ahorro para saber para qué es el dinero'],
         ['SOS ansias con respiración en caja y cuenta atrás','Consejos rápidos y tu propia razón para dejarlo, a un toque','Anota detonantes como estrés o café y descubre tus patrones'],
         ['Hitos de salud desde los primeros minutos hasta un año (información general, no consejo médico)','Recordatorios diarios que tú controlas','Comparte tu progreso con amigos'],
         ['Información de líneas de ayuda y acceso rápido a tu persona de apoyo','Tus datos para dejar de vapear se guardan en tu dispositivo','Español, inglés, árabe, turco, alemán y francés; tema claro y oscuro']],
  tail='Esta app es una herramienta de autoayuda. No ofrece consejo médico. Habla con un médico si necesitas ayuda para dejar la nicotina.'))
L['de']=dict(
 title='Rauchstopp: Dampfen aufhören',
 short='Dampfen aufhören mit Timer, Sparzähler und Craving SOS. Vape Rauchstopp App',
 hook='🚫 Rauchstopp: Dampfen aufhören - Vape Stopp Tag für Tag',
 intro='Du willst mit dem Dampfen aufhören? Diese Vape-Rauchstopp-App zeigt dir jeden dampffreien Tag auf einem Live-Timer, lässt dein gespartes Geld wachsen und gibt dir ein geführtes Craving SOS, wenn das Verlangen kommt. Hör mit dem Dampfen auf, beende den Vape-Konsum und werde nikotinfrei in deinem Tempo.',
 top=['Live-Timer für dampffreie Zeit: Tage, Stunden und Sekunden seit deinem Stopp','Spar-Zähler: sieh, was du beim Aufhören behältst','Craving SOS: Atemübung, schnelle Tipps und Countdown','Gesundheitsetappen: ein sanfter Zeitverlauf für deinen Rauchstopp','Statistik und Abzeichen: Serien, widerstandenes Verlangen und Auslöser'],
 secs=[
 ('⏱️','Timer zum Dampfen Aufhören und Vape Tracker','Mit dem Dampfen aufhören besteht aus kleinen Erfolgen. Unser Vape Tracker macht jeden Tag zu sichtbarem Fortschritt. Lege deinen Stopp-Zeitpunkt einmal fest und der Timer läuft live. Rückfall? Trag ihn ehrlich ein und mach weiter, denn Dampfen aufhören ist ein Weg, keine Prüfung.',['Vape Tracker mit Serien und bester Serie','Vermiedene Züge und gespartes Geld, live aktualisiert']),
 ('🆘','Craving SOS: Dampfen Aufhören, Wenn Es Schwer Wird','Verlangen ist beim Dampfen aufhören der schwerste Teil. Tippe auf Craving SOS und folge ein paar Minuten dem Atemkreis. Du bekommst schnelle Tipps, die Erinnerung an deinen Grund und das Geld, das du schon gespart hast. Die meisten Impulse vergehen. Jedes besiegte Verlangen macht es leichter, dampffrei zu bleiben.',['Geführte Atmung gegen das Verlangen zu dampfen','Einfache Alternativen, um im Moment nicht zu dampfen','Dein persönlicher Grund für den Rauchstopp, immer einen Tipp entfernt','Verlangen im Tagebuch festhalten und Auslöser wie Stress oder Kaffee erkennen']),
 ('💚','Gesundheitsetappen auf dem Weg zu Nikotinfrei','Nach dem Rauchstopp und dem Ende des Nikotinkonsums bemerken viele nach Tagen und Wochen kleine Veränderungen, etwa leichteres Atmen und besseren Schlaf. Unsere Etappen geben allgemeine Informationen darüber, was Menschen oft berichten. Jeder ist anders und diese App ist kein medizinischer Rat. Sprich mit einem Arzt oder nutze das Rauchfrei Telefon der BZgA (0800 8 31 31 31), wenn du Unterstützung brauchst.',['Zeitverlauf von den ersten Stunden bis zu Monaten ohne Dampfen','Motivation für jede Etappe deines Plans']),
 ('💰','Geld Sparen Beim Dampfen Aufhören','Dampfen geht schnell ins Geld. Gib ein, was du für Einweg-Vapes, Pods oder Liquid ausgibst, wähle deine Währung, und der Vape Tracker zeigt, wie viel du pro Tag, Woche und Monat sparst. Das wachsende Ersparte ist ein starker Grund, dampffrei zu bleiben.',['Für Einweg-Vapes, Pods und Liquid','Gespartes und vermiedene Züge auf dem Startbildschirm']),
 ('🔒','Privat und Auf Dich Zugeschnitten','Deine Daten zum Rauchstopp bleiben auf deinem Handy. Zum Start brauchst du kein Konto. Wähle zwischen Deutsch, Englisch, Arabisch, Türkisch, Spanisch und Französisch, mit hellem oder dunklem Design und sanften Erinnerungen.',['Sechs Sprachen, Arabisch mit voller Rechts-nach-links-Unterstützung','Tägliche Erinnerung, Sparziel und Infos zu Beratungstelefonen','Helles und dunkles Design','Keine Anmeldung nötig, um mit dem Dampfen aufzuhören']),
 ('🎯','Für Wen Diese Vape-Rauchstopp-App Ist','Ob Einweg-Vape, Pod oder Mod, ob du heute mit dem Dampfen aufhören oder erst reduzieren willst: Diese E-Zigaretten-Rauchstopp-App holt dich dort ab, wo du stehst.',[]),
 ('💡','Warum Einen Tracker Zum Dampfen Aufhören Nutzen','Wer mit dem Dampfen aufhört, sagt oft, dass sichtbarer Fortschritt motiviert. Der Vape Tracker zeigt Serie, Ersparnis und Verlangen an einem Ort. Nutze ihn als Rauchfrei-App, Nikotintagebuch oder einfachen dampffreien Zähler.',['Dampfen aufhören mit einem Plan für deine Gewohnheit','Nikotinfrei werden, Schritt für Schritt','Dampffrei bleiben mit täglicher Motivation']),
 ],
 cta='🚀 Starte Heute Deinen Rauchstopp',
 cta_body='Lade Rauchstopp: Dampfen aufhören jetzt herunter. Lege deinen Stopp-Zeitpunkt fest, erkenne deine Auslöser, besiege das Verlangen und genieße jeden dampffreien Tag. Dein Timer startet, sobald du startest.',
 support='Support und Anfragen: info@roidnet.com',
 disclaimer='Diese App ist ein Hilfsmittel zur Selbsthilfe. Sie gibt keinen medizinischen Rat. Sprich mit einem Arzt, wenn du Hilfe beim Nikotinstopp brauchst.',
 terms='Nutzungsbedingungen: https://roidnet.com/links/app-terms.html',
 new_play='🎉 Unsere Erste Version\n\n✅ Live-Timer zum Dampfen aufhören und Vape Tracker\n⚡ Craving SOS, das dir beim Aufhören hilft\n✨ Gespartes Geld und Gesundheitsetappen\n🛠️ Klarere Texte und Farben\n⭐ Gefällt dir die App? Deine Bewertung hilft uns!',
 ios=dict(name='Dampfen aufhören: VapeFree',sub='Craving SOS, Sparen, Serien',
  kw='rauchstopp,rauchfrei,vape,e-zigarette,nikotinfrei,timer,tagebuch,gesundheit,gewohnheit,geld,pod',
  promo='Verfolge jeden dampffreien Tag, sieh dein Erspartes wachsen und überstehe Verlangen mit einer geführten Atemübung. Deine Daten bleiben auf deinem Handy.',
  new='Version 1.0.0\n- Live-Timer zum Dampfen aufhören und Vape Tracker\n- Craving SOS, das dir beim Aufhören hilft\n- Sparziel, Gesundheitsetappen und tägliche Erinnerungen\n- Klarere Texte und Farben\n- Wenn dir die App gefällt, bewerte sie bitte.',
  head='Dampfen aufhören hilft dir, Tag für Tag mit dem Dampfen aufzuhören. Sieh deinen Live-Timer für dampffreie Zeit, dein gespartes Geld und deine Serie und überstehe jedes Verlangen mit einem geführten Atembildschirm.\n\nLege deinen Stopp-Zeitpunkt einmal fest, den Rest übernimmt der Tracker. Bei einem Rückfall trage ihn ein und mach weiter. Deine beste Serie geht nie verloren.',
  heads=['FORTSCHRITT VERFOLGEN','VERLANGEN BESIEGEN','MOTIVIERT BLEIBEN','HILFE UND DATENSCHUTZ'],
  items=[['Live-Timer für jeden Tag, jede Stunde und Sekunde seit deinem Stopp','Gespartes Geld und vermiedene Züge, berechnet aus deinen früheren Ausgaben','Serien, Abzeichen und ein Verlangen-Diagramm für 7 Tage','Ein Sparziel, damit du weißt, wofür das Geld ist'],
         ['Craving SOS mit Boxatmung und Countdown','Schnelle Tipps und dein eigener Grund, einen Tipp entfernt','Auslöser wie Stress oder Kaffee eintragen und Muster erkennen'],
         ['Gesundheitsetappen von den ersten Minuten bis zu einem Jahr (allgemeine Information, kein medizinischer Rat)','Tägliche Erinnerungen, die du steuerst','Teile deinen Fortschritt mit Freunden'],
         ['Infos zu Beratungstelefonen und Kurzwahl zu deinem Unterstützer','Deine Daten zum Dampfstopp werden auf deinem Gerät gespeichert','Deutsch, Englisch, Arabisch, Türkisch, Spanisch und Französisch; helles und dunkles Design']],
  tail='Diese App ist ein Hilfsmittel zur Selbsthilfe. Sie gibt keinen medizinischen Rat. Sprich mit einem Arzt, wenn du Hilfe beim Nikotinstopp brauchst.'))
L['fr']=dict(
 title='Arrêter la Vape: Compteur',
 short='Arrêter la vape et la puff: compteur, économies et SOS envie pour arrêter',
 hook='🚫 Arrêter la Vape: Compteur - Arrête la Vape Jour Après Jour',
 intro='Tu veux arrêter la vape ? Cette appli pour arrêter la vape et la puff affiche chaque jour sans vape sur un compteur en direct, fait grandir ton argent économisé et te donne un SOS envie guidé quand l\'envie arrive. Arrête la cigarette électronique, arrête de vapoter et dis adieu à la nicotine à ton rythme.',
 top=['Compteur en direct sans vape : jours, heures et secondes depuis ton arrêt','Argent économisé : vois ce que tu gardes en arrêtant la vape','SOS envie : respiration, astuces rapides et compte à rebours','Étapes de santé : un calendrier doux pour ton parcours','Stats et badges : séries, envies surmontées et déclencheurs'],
 secs=[
 ('⏱️','Compteur pour Arrêter la Vape et Suivi Vape','Arrêter la vape se construit avec de petites victoires. Notre suivi vape transforme chaque jour en progrès visible. Indique le moment de ton arrêt une fois et le compteur tourne en direct. Un craquage ? Note-le honnêtement et continue, car arrêter de vapoter est un chemin, pas un examen.',['Suivi vape avec séries et meilleure série','Bouffées évitées et argent économisé, en temps réel']),
 ('🆘','SOS Envie : Arrête la Vape Quand C\'est Dur','L\'envie est le plus difficile quand on arrête la vape. Touche SOS envie et suis le cercle de respiration quelques minutes. Reçois des astuces rapides, le rappel de ta raison d\'arrêter la puff et l\'argent déjà économisé. La plupart des envies passent. Chaque envie vaincue t\'aide à rester sans vape.',['Respiration guidée pour calmer l\'envie de vapoter','Alternatives simples pour arrêter de vapoter sur le moment','Ta raison d\'arrêter la vape, toujours à un geste','Note tes envies et repère des déclencheurs comme le stress ou le café']),
 ('💚','Étapes de Santé pour Arrêter la Nicotine','Quand on arrête la vape et la nicotine, beaucoup remarquent de petits changements en quelques jours ou semaines, comme respirer plus facilement ou mieux dormir. Nos étapes donnent des informations générales sur ce que les gens rapportent souvent. Chacun est différent et cette appli n\'est pas un avis médical. Parles-en à un médecin ou appelle Tabac Info Service au 39 89 si tu as besoin de soutien.',['Calendrier des premières heures jusqu\'à plusieurs mois sans vape','De la motivation pour chaque étape de ton plan']),
 ('💰','Économise de l\'Argent en Arrêtant la Vape','Vapoter coûte vite cher. Indique ce que tu dépenses en jetables, pods ou e-liquide, choisis ta devise et le suivi montre combien tu économises chaque jour, semaine et mois. Voir les économies grandir est une excellente raison de rester sans vape.',['Compatible jetables, pods et e-liquide','Économies et bouffées évitées sur ton écran d\'accueil']),
 ('🔒','Privée et Faite pour Toi','Tes données pour arrêter la vape restent sur ton téléphone. Aucun compte n\'est nécessaire pour commencer. Choisis entre français, anglais, arabe, turc, espagnol et allemand, avec thème clair ou sombre et rappels discrets.',['Six langues, avec prise en charge complète de la droite vers la gauche pour l\'arabe','Rappel quotidien, objectif d\'épargne et infos sur les lignes d\'aide','Thème clair et sombre','Sans inscription pour arrêter la vape']),
 ('🎯','Pour Qui Est Cette Appli pour Arrêter la Vape','Que tu utilises des jetables, des pods ou des mods, que tu veuilles arrêter la puff aujourd\'hui ou d\'abord réduire, cette appli pour arrêter la cigarette électronique t\'accompagne là où tu en es.',[]),
 ('💡','Pourquoi Utiliser un Suivi pour Arrêter de Vapoter','Ceux qui arrêtent de vapoter disent souvent que voir leurs progrès les aide à tenir. Le suivi vape montre ta série, tes économies et tes envies au même endroit. Utilise-le comme appli pour arrêter de fumer, journal de nicotine ou simple compteur sans vape.',['Arrête de vapoter avec un plan adapté à ton habitude','Arrête la nicotine étape par étape, à ton rythme','Reste sans vape avec une motivation quotidienne']),
 ],
 cta='🚀 Commence Aujourd\'hui à Arrêter la Vape',
 cta_body='Télécharge Arrêter la Vape: Compteur maintenant. Indique ton moment d\'arrêt, découvre tes déclencheurs, vaincs les envies et savoure chaque jour sans vape. Ton compteur démarre dès que tu démarres.',
 support='Assistance et questions : info@roidnet.com',
 disclaimer='Cette appli est un outil d\'aide personnelle. Elle ne donne pas de conseil médical. Parles-en à un médecin si tu as besoin d\'aide pour arrêter la nicotine.',
 terms='Conditions d\'utilisation : https://roidnet.com/links/app-terms.html',
 new_play='🎉 Notre Première Version\n\n✅ Compteur en direct pour arrêter la vape et suivi vape\n⚡ SOS envie pour t\'aider à arrêter de vapoter\n✨ Argent économisé et étapes de santé\n🛠️ Texte et couleurs plus clairs\n⭐ Tu aimes l\'appli ? Ta note nous aide à grandir !',
 ios=dict(name='Arrêter la Vape: VapeFree',sub='SOS envie, économies, séries',
  kw='puff,cigarette,électronique,nicotine,fumer,compteur,argent,santé,journal,habitude,pod,jetable,suivi',
  promo='Suis chaque jour sans vape, vois tes économies grandir et surmonte les envies avec un minuteur de respiration guidée. Tes données restent sur ton téléphone.',
  new='Version 1.0.0\n- Compteur en direct pour arrêter la vape et suivi vape\n- SOS envie pour t\'aider à arrêter de vapoter\n- Objectif d\'épargne, étapes de santé et rappels quotidiens\n- Texte et couleurs plus clairs\n- Si tu aimes l\'appli, merci de la noter.',
  head='Arrêter la Vape t\'aide à arrêter de vapoter jour après jour. Vois ton compteur en direct sans vape, ton argent économisé et ta série, et surmonte chaque envie avec un écran de respiration guidée.\n\nIndique le moment de ton arrêt une fois et le suivi fait le reste. Si tu craques, note-le et continue. Ta meilleure série n\'est jamais perdue.',
  heads=['SUIS TES PROGRÈS','VAINCS LES ENVIES','RESTE MOTIVÉ','SOUTIEN ET CONFIDENTIALITÉ'],
  items=[['Compteur en direct de chaque jour, heure et seconde depuis ton arrêt','Argent économisé et bouffées évitées selon ce que tu dépensais','Séries, badges et graphique des envies sur 7 jours','Un objectif d\'épargne pour savoir à quoi sert l\'argent'],
         ['SOS envie avec respiration en carré et compte à rebours','Astuces rapides et ta propre raison d\'arrêter, à un geste','Note des déclencheurs comme le stress ou le café et repère tes habitudes'],
         ['Étapes de santé des premières minutes jusqu\'à un an (information générale, pas un avis médical)','Rappels quotidiens que tu contrôles','Partage tes progrès avec tes amis'],
         ['Infos sur les lignes d\'aide dont le 39 89 et raccourci vers ta personne de soutien','Tes données pour arrêter la vape sont stockées sur ton appareil','Français, anglais, arabe, turc, espagnol et allemand ; thème clair et sombre']],
  tail='Cette appli est un outil d\'aide personnelle. Elle ne donne pas de conseil médical. Parles-en à un médecin si tu as besoin d\'aide pour arrêter la nicotine.'))

# es-419 (Latin America): Spanish listing with regional wording. Same images as es.
import copy
def _lat(x):
    if isinstance(x,str):
        for a,b in [('caladas','inhalaciones'),('Caladas','Inhalaciones'),('calada','inhalación')]: x=x.replace(a,b)
        return x
    if isinstance(x,list): return [_lat(i) for i in x]
    if isinstance(x,tuple): return tuple(_lat(i) for i in x)
    if isinstance(x,dict): return {k:_lat(v) for k,v in x.items()}
    return x
L['es419']=_lat(copy.deepcopy(L['es']))
L['es419']['ios']['kw']=L['es419']['ios']['kw'].replace('electrónico','vapeador')
for l,d in L.items():
    out=[d['hook'],'',d['intro'],'']+['✅ '+x for x in d['top']]+['']
    secs=d['secs']
    def build(secs):
        o=[]
        for ic,h,body,bul in secs:
            o+=[f'{ic} {h}','',body,'']+['✅ '+b for b in bul]+(['']if bul else [])
        return o
    if len('\n'.join(out+build(secs)+[d['cta'],'',d['cta_body'],'',d['support'],'',d['disclaimer']]))>3990: secs=[(a,b,c,[] if a=='💡' else e) for a,b,c,e in secs if a!='🎯']
    for ic,h,body,bul in secs:
        out+=[f'{ic} {h}','',body,'']+['✅ '+b for b in bul]+(['']if bul else [])
    out+=[d['cta'],'',d['cta_body'],'',d['support'],'',d['disclaimer']]
    full='\n'.join(out).strip()+'\n'
    open(S+f'title_{l}.txt','w').write(d['title']); open(S+f'short_{l}.txt','w').write(d['short'])
    open(S+f'full_{l}.txt','w').write(full); open(S+f'whats_new_{l}.txt','w').write(d['new_play'])
    i=d['ios']; body=i['head']+'\n\n'
    for h,its in zip(i['heads'],i['items']): body+=h+'\n'+'\n'.join('- '+x for x in its)+'\n\n'
    body+=i['tail']+'\n\n'+d['support']+'\n'+d['terms']+'\n'
    md=f"# App Store listing ({l.upper()})\n\n**Name** ({len(i['name'])}/30): {i['name']}\n\n**Subtitle** ({len(i['sub'])}/30): {i['sub']}\n\n**Keyword field** ({len(i['kw'])}/100): {i['kw']}\n\n**Promotional text** ({len(i['promo'])}/170): {i['promo']}\n\n**Categories:** Primary Health & Fitness, Secondary Lifestyle\n\n**What's New:**\n\n{i['new']}\n\n**Description** ({len(body.strip())}/4000):\n\n{body}"
    open(S+f'ios_listing_{l}.md','w').write(md)
    # Play listing summary
    open(S+f'listing_{l}.md','w').write(f"# Play listing ({l.upper()})\n\n**Title** ({len(d['title'])}/30): {d['title']}\n\n**Short** ({len(d['short'])}/80): {d['short']}\n\n**Full description** ({len(full.strip())}/4000): see full_{l}.txt\n")
    chk=[('title',len(d['title']),30),('short',len(d['short']),80),('full',len(full.strip()),4000),('promo',len(i['promo']),170),('name',len(i['name']),30),('sub',len(i['sub']),30),('kw',len(i['kw']),100),('new',len(d['new_play']),500)]
    print(l,[(n,a,b) for n,a,b in chk],'OVER' if any(a>b for _,a,b in chk) else 'ok')
    # no duplicate words between Apple name, subtitle, keywords
    import re
    w=lambda s:set(re.findall(r"[\wçğıöşüÇĞİÖŞÜéèêàâùûîôœäÄßñ-]+",s.lower()))
    dup=(w(i['name'])&w(i['sub']))|(w(i['name'])&set(i['kw'].split(',')))|(w(i['sub'])&set(i['kw'].split(',')))
    kws=i['kw'].split(','); dupk={k for k in kws if kws.count(k)>1}
    print('  dup words:',dup|dupk)
