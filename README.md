# 📱 Test_Luxury - iOS Stock App

Простое iOS приложение для просмотра списка акций с поиском и избранным.

## ✨ Функции

- **Список акций** - название, тикер, цена, изменение, логотип
- **Поиск** - по названию компании или тикеру в реальном времени
- **Избранное** - добавление/удаление акций с локальным сохранением
- **Современный UI** - плавные анимации, адаптивный дизайн

## 🛠 Технологии

- **Swift** + **UIKit** + **SnapKit**
- **URLSession** для API
- **UserDefaults** для хранения
- **MVVM** архитектура

## 🔌 API

Получает данные с: `https://mustdev.ru/api/stocks.json`

## 📁 Структура

```
Test_Luxury/
├── ViewController.swift          # Главный экран
├── SearchViewController.swift    # Поиск
├── StockTableViewCell.swift     # Ячейка акции
├── Models.swift                 # Модели данных
├── StocksService.swift          # API сервис
├── FavoritesManager.swift       # Избранное
├── Constants.swift              # Константы
└── Extensions.swift             # Расширения
```
