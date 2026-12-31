import speech_recognition as sr

print("Listando microfones disponíveis...")
for index, name in enumerate(sr.Microphone.list_microphone_names()):
    print(f"Microfone {index}: {name}")