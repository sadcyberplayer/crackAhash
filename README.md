# 🔐 crackAhash — Hash Identification, Cracking & Time Estimator

A beginner-friendly bash tool for identifying hashes, cracking them with wordlists, and estimating how long brute force would take on your machine. Built for cybersecurity students, ethical hackers, and bug bounty hunters.

---

## 🛠️ Features

- **Identify a Hash** — automatically detects hash type, counts length, and predicts the most likely algorithm.
- **Benchmark Your Machine** — runs hashcat on a specific hash mode and shows your cracking speed in MH/s.
- **Estimate Cracking Time** — calculates how long brute force would take based on password length, charset, and machine speed.
- **Crack with Wordlist** — cracks hashes using rockyou.txt or a custom wordlist.
- **Crack with Brute Force** — tries every possible combination with no wordlist needed.
- **Full Auto (Wordlist)** — identifies the hash then cracks it with a wordlist in one run.
- **Full Auto (No Wordlist)** — identifies the hash, estimates cracking time, then brute forces it in one run.

---

## 📋 Requirements

- Linux (Kali recommended)
- hashid
- hashcat
- python3

Install dependencies:

```bash
# install hashid
pip install hashid

# install hashcat
sudo apt install hashcat -y
```

---

## 🚀 How to Run

```bash
# give the script execute permission
chmod +x crackAhash.sh

# run the tool
./crackAhash.sh
```

---

## 📁 Project Structure

```
crackAhash/
│
└── crackAhash.sh     ← the main tool
└── README.md         ← this file
```

---

## 📖 How It Works

### Hash Identification
Uses `hashid -m` to identify the hash type and display the matching Hashcat mode number.

### Cracking with Wordlist
Uses `hashcat -m <mode> -a 0 <hash> <wordlist>` to attempt cracking with a wordlist attack.

### Cracking with Brute Force (No Wordlist)
Uses `hashcat -m <mode> -a 3 <hash> <mask>` to try every possible combination automatically.
The mask is built based on the password length and character set you choose:
```
?d = digits 0-9
?l = lowercase a-z
?u = uppercase A-Z
?a = all characters
```
Example for 8-character all-chars password: `?a?a?a?a?a?a?a?a`

### Time Estimation
Based on three values:
- **Password length** — how many characters
- **Character set size** — how many possible characters (a-z = 26, a-z+A-Z+0-9 = 62)
- **MH/s** — your machine's cracking speed from hashcat benchmark

```
Total Combinations = charset_size ^ password_length
Cracking Speed     = MH/s × 1,000,000
Estimated Time     = Total Combinations / Cracking Speed
```

### Example
```
Password length  = 8
Character set    = 62 (a-z, A-Z, 0-9)
Total guesses    = 62^8 = 218,340,105,584,896
MD5 speed        = 134.2 MH/s = 134,200,000 hashes/sec
Estimated time   = 218,340,105,584,896 / 134,200,000 = ~1,627,720 seconds = ~18 days
```

---

## ⚠️ Disclaimer

This tool is for **educational purposes only**. Only use it on hashes you own or have permission to test. Unauthorized hash cracking is illegal.

---

## 👤 Author

Made by sadcyberplayer with the help of ClaudeAI.

---

## 📄 License

MIT License — free to use and modify for educational purposes.

---

## ⭐ Support

If you found this tool useful, give it a **star** on GitHub — it means a lot!

You can also support the developer by sending any amount of **USDT (BSC (BEP20))**:

```
Address: [0xbe9d61ce0cd81a887107ca976ca8a0cf25828ed1]
```
