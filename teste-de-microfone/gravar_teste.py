import speech_recognition as sr

def gravar_teste():
    recognizer = sr.Recognizer()
    
    # Vamos usar o índice 0 (Sound Mapper) que é o mais seguro
    # Se quiseres testar especificamente o Fuxi, troca o 0 pelo 1
    with sr.Microphone(device_index=0) as source:
        print("\n--- PREPARANDO... ---")
        print("Ajustando ruído ambiente... (Fique em silêncio)")
        recognizer.adjust_for_ambient_noise(source, duration=1)
        
        print("\n--- GRAVANDO AGORA (5 SEGUNDOS) ---")
        print("Fale: 'Teste de som, um dois três, Minimy'.")
        
        # Grava o áudio puro
        audio_data = recognizer.listen(source, timeout=5, phrase_time_limit=5)
        print("--- Gravação finalizada ---")
        
        # Salva o arquivo no computador para você ouvir
        with open("teste_minimy.wav", "wb") as f:
            f.write(audio_data.get_wav_data())
            print("Arquivo 'teste_minimy.wav' salvo na pasta do projeto!")

if __name__ == "__main__":
    gravar_teste()