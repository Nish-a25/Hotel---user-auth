<!-- readme -->
# Hotels App with User Authentication 🏨🔐

A full-stack CRUD application for managing hotel records, secured with token-based user authentication, built with:

- **Frontend:** Flutter
- **Backend:** Django + Django REST Framework
- **Auth:** Token Authentication (DRF) — handled by the `user` app
- **CRUD:** Hotel management — handled by the `myapp` app
- **Database:** Default Django DB (SQLite unless configured otherwise)

## 📸 Screenshots

| Login | Register | Hotels List |
|---|---|---|
| ![Login Screen](screenshot1.png) | ![Register Screen](screenshot2.png) | ![Hotels List](screenshot3.png) |

| Add Hotel | Edit Hotel | Profile |
|---|---|---|
| ![Add Hotel](screenshot4.png) | ![Edit Hotel](screenshot5.png) | ![Profile Screen](screenshot6.png) |

![Delete Confirmation](screenshot7.png)

> Screenshots (`screenshot1.png` – `screenshot7.png`) are expected directly alongside this README — no subfolder needed.

## ✨ Features

- User registration and login with token-based authentication (`user` app)
- View, add, edit, and delete hotels (`myapp` app)
- Each user only sees and manages their own hotels (`owner` field on `hotelDetails`)
- Profile view/update (first name, last name)
- Logout support
- Clean separation: auth logic lives in `user`, hotel logic lives in `myapp`

## 🗂️ Project Structure
