from GoogleNews import GoogleNews
import pandas as pd
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By
from webdriver_manager.chrome import ChromeDriverManager
import time

# Google News ayarları
googlenews = GoogleNews(lang='tr', region='TR')

# Arama
googlenews.search("Diyanet İşleri Başkanlığı")

data = []

# İlk 5 sayfayı gez (yaklaşık 50-100 haber)
for page in range(1, 6):
    googlenews.get_page(page)
    results = googlenews.result()

    for r in results:
        url = r['link']
        title = r['title']
        date = r['date']

        data.append({
            "id": len(data) + 1,
            "url": url,
            "title": title,
            "content": "",  # içerik boş, daha sonra Selenium ile doldurulacak
            "date": date
        })

# DataFrame oluştur
df = pd.DataFrame(data)
pd.set_option("display.max_colwidth", None)

print("Toplam haber sayısı:", len(df))

# ------------------------------
# Selenium ile içerikleri çekme
# ------------------------------
options = webdriver.ChromeOptions()
options.add_argument("--headless")  # Tarayıcı açılmasın
options.add_argument("--no-sandbox")
options.add_argument("--disable-dev-shm-usage")

driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()), options=options)

contents = []

for i, url in enumerate(df['url']):
    try:
        driver.get(url)
        time.sleep(3)  # sayfanın yüklenmesi için bekle

        # sayfadaki tüm <p> etiketlerini çek
        paragraphs = driver.find_elements(By.TAG_NAME, "p")
        content = " ".join([p.text for p in paragraphs])
    except:
        content = ""
    
    contents.append(content)
    print(f"{i+1}/{len(df)} haber çekildi.")

driver.quit()

# İçerikleri DataFrame'e ekle
df['content'] = contents

# CSV olarak kaydet
df.to_csv("haberler_full.csv", index=False, encoding="utf-8-sig")
print("Tüm içerikler çekildi ve haberler_full.csv olarak kaydedildi.")
