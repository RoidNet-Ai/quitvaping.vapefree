"""Builds the key file for tool/i18n/addkeys.py from the content modules.
Run from the repo root: python3 tool/content/build_keys.py /tmp/keys.txt (one-off, content is now in the string tables)."""
import importlib.util,sys,pathlib
here=pathlib.Path(__file__).parent
def load(n):
    s=importlib.util.spec_from_file_location(n,here/(n+'.py')); m=importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
a=load('lessons_en_ar');b=load('lessons_tr_es');c=load('lessons_de_fr');e=load('exercises')
L={'en':a.EN,'ar':a.AR,'tr':b.TR,'es':b.ES,'de':c.DE,'fr':c.FR}
N=len(a.EN)
for k,v in L.items(): assert len(v)==N,(k,len(v))
for k,v in e.EX.items(): assert len(v)==4 and [len(x[2]) for x in v]==[5,5,4,4],k
UI={
'en':dict(learnTitle='Learn',learnTabLessons='Lessons',learnTabExercises='Exercises',learnHomeTitle='Lessons and exercises',learnHomeSub='{n} short lessons and 4 guided exercises',lessonNum='Lesson {n}',exStep='Step {n} of {total}',exNext='Next',exStart='Start',exDone='Done',exDoneMsg='Well done. Notice how you feel now.',learnDisclaimer='General self-help information. It is not medical advice.'),
'ar':dict(learnTitle='تعلّم',learnTabLessons='دروس',learnTabExercises='تمارين',learnHomeTitle='دروس وتمارين',learnHomeSub='{n} درسًا قصيرًا و٤ تمارين موجّهة',lessonNum='الدرس {n}',exStep='الخطوة {n} من {total}',exNext='التالي',exStart='ابدأ',exDone='تم',exDoneMsg='أحسنت. لاحظ شعورك الآن.',learnDisclaimer='معلومات عامة للمساعدة الذاتية وليست نصيحة طبية.'),
'tr':dict(learnTitle='Öğren',learnTabLessons='Dersler',learnTabExercises='Egzersizler',learnHomeTitle='Dersler ve egzersizler',learnHomeSub='{n} kısa ders ve 4 rehberli egzersiz',lessonNum='Ders {n}',exStep='Adım {n} / {total}',exNext='İleri',exStart='Başla',exDone='Bitti',exDoneMsg='Aferin. Şimdi nasıl hissettiğine bak.',learnDisclaimer='Genel kendine yardım bilgisidir. Tıbbi tavsiye değildir.'),
'es':dict(learnTitle='Aprende',learnTabLessons='Lecciones',learnTabExercises='Ejercicios',learnHomeTitle='Lecciones y ejercicios',learnHomeSub='{n} lecciones cortas y 4 ejercicios guiados',lessonNum='Lección {n}',exStep='Paso {n} de {total}',exNext='Siguiente',exStart='Empezar',exDone='Listo',exDoneMsg='Bien hecho. Fíjate en cómo te sientes ahora.',learnDisclaimer='Información general de autoayuda. No es consejo médico.'),
'de':dict(learnTitle='Lernen',learnTabLessons='Lektionen',learnTabExercises='Übungen',learnHomeTitle='Lektionen und Übungen',learnHomeSub='{n} kurze Lektionen und 4 geführte Übungen',lessonNum='Lektion {n}',exStep='Schritt {n} von {total}',exNext='Weiter',exStart='Start',exDone='Fertig',exDoneMsg='Gut gemacht. Spüre, wie du dich jetzt fühlst.',learnDisclaimer='Allgemeine Selbsthilfe-Information. Kein medizinischer Rat.'),
'fr':dict(learnTitle='Apprendre',learnTabLessons='Leçons',learnTabExercises='Exercices',learnHomeTitle='Leçons et exercices',learnHomeSub='{n} courtes leçons et 4 exercices guidés',lessonNum='Leçon {n}',exStep='Étape {n} sur {total}',exNext='Suivant',exStart='Commencer',exDone='Terminé',exDoneMsg='Bravo. Remarque comment tu te sens maintenant.',learnDisclaimer="Informations générales d'auto-assistance. Pas un avis médical."),
}
out=[]
for lang in ['en','ar','tr','es','de','fr']:
    out.append('@'+lang)
    for k,v in UI[lang].items(): out.append(f'{k}={v}')
    for i,(t,b_) in enumerate(L[lang],1): out+= [f'lsn{i:02d}T={t}',f'lsn{i:02d}B={b_}']
    for j,(t,intro,steps) in enumerate(e.EX[lang],1):
        out+=[f'ex{j}T={t}',f'ex{j}I={intro}']+[f'ex{j}s{k}={s}' for k,s in enumerate(steps,1)]
open(sys.argv[1],'w').write('\n'.join(out)+'\n'); print(len(out),'lines;',N,'lessons')
