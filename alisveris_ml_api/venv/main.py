from fastapi import FastAPI
import pyodbc
import pandas as pd
import json
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

app = FastAPI()

# Veritabanı Ayarların
SERVER = r'DESKTOP-K1NNLIF\SQLEXPRESS'
DATABASE = 'AlisverisDb'
CONNECTION_STRING = f"DRIVER={{SQL Server}};SERVER={SERVER};DATABASE={DATABASE};Trusted_Connection=yes;"

@app.get("/")
def read_root():
    return {"mesaj": "Favori ve Satın Alma Destekli Yapay Zeka Aktif!"}

@app.get("/recommend/{user_id}")
def get_recommendations(user_id: int):
    try:
        conn = pyodbc.connect(CONNECTION_STRING)
        
        # 1. Tüm ilanları çek
        query_products = "SELECT Id, Title, Category, BuyerId FROM Products"
        df_products = pd.read_sql(query_products, conn)
        
        # Boş (NaN) verileri temizle
        df_products['Category'] = df_products['Category'].fillna("")
        df_products['Title'] = df_products['Title'].fillna("")
        df_products['BuyerId'] = df_products['BuyerId'].fillna(-1)

        # 2. ÜÇLÜ ETKİLEŞİMİ ÇEK VE PUANLA (Mükemmel Zeka)
        query_interactions = f"""
            -- 1. Satın Almalar (5 Puan)
            SELECT Id AS ProductId, 5 AS InteractionWeight FROM Products WHERE BuyerId = {user_id}
            UNION ALL
            -- 2. Favoriler (3 Puan)
            SELECT ProductId, 3 AS InteractionWeight FROM Favorites WHERE UserId = {user_id}
            UNION ALL
            -- 3. Tıklamalar/Görüntülenmeler (1 Puan)
            SELECT ProductId, 1 AS InteractionWeight FROM ProductViews WHERE UserId = {user_id}
        """
        
        try:
            df_interactions = pd.read_sql(query_interactions, conn)
        except Exception as sql_err:
            return {"hata": f"SQL Hatası (Tablo adlarını kontrol et): {str(sql_err)}"}
            
        conn.close()

        # Kullanıcı bir ürünü hem favorilemiş hem almışsa puanları topla (3+5 = 8 Puan)
        if not df_interactions.empty:
            df_interactions = df_interactions.groupby('ProductId')['InteractionWeight'].sum().reset_index()

        available_products = df_products[df_products['BuyerId'] == -1]

        # SOĞUK BAŞLANGIÇ
        if df_interactions.empty or available_products.empty:
            fallback_ids = available_products.tail(50)['Id'].tolist()
            return {
                "kullanici_id": user_id,
                "onerilen_urun_idleri": fallback_ids,
                "mesaj": "Kullanıcının henüz favorisi veya satın alması yok. Genel öneriler (Soğuk Başlangıç) sunuldu."
            }

        # --- 3. AĞIRLIKLI YAPAY ZEKA ---
        df_products['Features'] = df_products['Category'] + " " + df_products['Title']
        vectorizer = TfidfVectorizer()
        tfidf_matrix = vectorizer.fit_transform(df_products['Features'])

        df_products_reset = df_products.reset_index()
        merged = pd.merge(df_interactions, df_products_reset, left_on='ProductId', right_on='Id')
        
        interacted_indices = merged['index'].tolist()
        interaction_weights = merged['InteractionWeight'].tolist()

        # Favoriler ve Satın Almalara göre ağırlıklı ortalama (Zevk Profili)
        user_profile = np.average(tfidf_matrix[interacted_indices].toarray(), axis=0, weights=interaction_weights)

        # Satılmamış ürünlerle benzerliği ölç
        available_indices = available_products.index.tolist()
        similarities = cosine_similarity(user_profile.reshape(1, -1), tfidf_matrix[available_indices])
        sim_scores = list(enumerate(similarities[0]))
        # YENİ KOD: Ana akış için ilk 50 ürünü (veya ne kadar istersen) al
        sim_scores = sorted(sim_scores, key=lambda x: x[1], reverse=True)
        top_indices = [i[0] for i in sim_scores[:50]] # 5 yerine 50 yaptık
        recommended_ids = available_products.iloc[top_indices]['Id'].tolist()

        return {
            "kullanici_id": user_id,
            "onerilen_urun_idleri": recommended_ids,
            "mesaj": "Ana akış için kişiselleştirilmiş sıralama oluşturuldu."
        }

    except Exception as e:
        return {"hata": f"Yapay Zeka Hatası: {str(e)}"}