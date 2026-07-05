# 🏢 Earthquake-Structure-TMD-Simulation

[![MATLAB](https://img.shields.io/badge/Platform-MATLAB%20R2020a+-blue.svg?style=flat-square&logo=mathworks)](https://www.mathworks.com/products/matlab.html)
[![Simulink](https://img.shields.io/badge/Simulation-Simulink-orange.svg?style=flat-square)](https://www.mathworks.com/products/simulink.html)
[![Dynamics](https://img.shields.io/badge/Theory-Structural%20Dynamics-green.svg?style=flat-square)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](LICENSE)

Bu proje; deprem uyarımı (ground motion) altındaki çok katlı bir yapının dinamik davranışını ve yapıya eklenen **Tuned Mass Damper (TMD - Ayarlı Kütle Sönümleyici)** sisteminin sönümleme etkisini **MATLAB** ve **Simulink** üzerinde modelleyen ve simüle eden bir yapı dinamiği çalışmasıdır.

---

## 📐 Simülasyon Teorisi ve Parametreler

Sistem, deprem ivmesiyle uyarılan tek serbestlik dereceli (SDOF) bir ana bina ve ona bağlı bir TMD kütlesinden oluşur. 

*   **Den Hartog Yöntemi:** Sönümleyici parametreleri ($m_d$, $k_d$, $c_d$), yapı dinamik teorisindeki optimal sönümleme oranları ve frekans oranları hesaplanarak Den Hartog formülleri ile optimize edilmiştir:
    
$$\text{Optimal Kütle Oranı: } \mu = \frac{m_d}{m}$$

$$\text{Optimal Frekans Oranı: } f_{opt} = \frac{1}{1 + \mu}$$

*   **Deprem Veri Kümesi (`Earthquakes 2.xlsx`):** Gerçek depremlere ait zaman serisi ivme kayıtları Excel dosyasından okunur ve yapıya taban uyarımı ($a_{ground}(t)$) olarak uygulanır.

---

## 📁 Proje Yapısı

```
matlab_eartquakes/
│
├── run_homework.m           # Ana çalıştırma, parametre atama ve grafik çizim betiği
├── create_simulink_model.m  # Simulink model bloklarını programatik inşa eden betik
├── homework_model.slx       # Yapı-TMD entegre Simulink modeli
│
├── Earthquakes 2.xlsx       # Gerçek deprem ivme kayıtlarının bulunduğu veri kümesi
├── README.md                # Proje dökümantasyonu
└── .gitignore               # MATLAB/Simulink ve gereksiz dosyaları dışlama listesi
```

---

## ⚙️ Kurulum ve Çalıştırma

### 1. Önkoşullar
*   Bilgisayarınızda **MATLAB** ve **Simulink** kurulu olmalıdır.

### 2. Simülasyonu Başlatma
1.  MATLAB arayüzünde projenin bulunduğu dizine gidin.
2.  Komut penceresinde (Command Window) aşağıdaki komutu yazarak simülasyonu başlatın:
    ```matlab
    >> run_homework
    ```

Bu komut:
*   Varsayılan öğrenci katsayısına göre kütle, yay sabiti ve optimal sönümleyici parametrelerini hesaplayacaktır.
*   `Earthquakes 2.xlsx` dosyasından ilgili deprem ivme verisini yükleyecektir.
*   Simulink modelini (`homework_model.slx`) koşturacaktır.
*   Simülasyon sonuçlarını (Binanın deplasman değişimi ve mutlak ivme spektrumu) grafikler halinde ekrana çizecektir.

---

## 📝 Lisans

Bu proje **MIT Lisansı** altında lisanslanmıştır.
