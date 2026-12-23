"""An eight-bar answering phrase for the Mossbeck strings."""
from pathlib import Path
exec(Path(__file__).with_name("score.py").read_text().split("def noise(")[0])
beat = 60/76
reply = bed(beat*32)
for bar, (third, fifth) in enumerate([(78,81),(74,78),(71,74),(73,76),
                                      (69,74),(73,78),(71,78),(76,81)]):
    offset = beat * 4*bar
    tone(reply,offset+beat*.76,third,.20,1.25,-.32,.32)
    tone(reply,offset+beat*2.68,fifth,.15,1.42,.36,.44)
    if bar%2:
        tone(reply,offset+beat*3.4,third-12,.09,1.56,.1,.42)
write("turning",reply,.45)
