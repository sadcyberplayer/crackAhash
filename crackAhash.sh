#!/bin/bash

# ============================================================
# crackAhash — Hash Identification, Cracking & Time Estimator
# Author: sadcyberplayer + ClaudeAI
# Dependencies: hashid, hashcat
# ============================================================

# ---- COLORS ----
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
RESET='\033[0m'

# ---- BANNER ----
banner() {
    echo -e "${RED}"
    echo "   ██████╗██████╗  █████╗  ██████╗██╗  ██╗ █████╗ ██╗  ██╗ █████╗ ███████╗██╗  ██╗"
    echo "  ██╔════╝██╔══██╗██╔══██╗██╔════╝██║ ██╔╝██╔══██╗██║  ██║██╔══██╗██╔════╝██║  ██║"
    echo "  ██║     ██████╔╝███████║██║     █████╔╝ ███████║███████║███████║███████╗███████║"
    echo "  ██║     ██╔══██╗██╔══██║██║     ██╔═██╗ ██╔══██║██╔══██║██╔══██║╚════██║██╔══██║"
    echo "  ╚██████╗██║  ██║██║  ██║╚██████╗██║  ██╗██║  ██║██║  ██║██║  ██║███████║██║  ██║"
    echo "   ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝"
    echo -e "${RESET}"
    echo -e "${WHITE}         Hash Identification, Cracking & Time Estimator Tool${RESET}"
    echo -e "${YELLOW}                     github.com/sadcyberplayer${RESET}"
    echo -e "${YELLOW}                      Version: 1.0 (May 2026)${RESET}"
    echo ""
}

# ---- CHECK DEPENDENCIES ----
check_dependencies() {
    echo -e "${CYAN}[*] Checking dependencies...${RESET}"
    local missing=0

    # check if hashid is installed
    if ! command -v hashid &> /dev/null; then
        echo -e "${RED}[!] hashid is not installed. Dude, Install it with: sudo apt install hashid${RESET}"
        missing=1
    else
        echo -e "${GREEN}[+] hashid found${RESET}"
    fi

    # check if hashcat is installed
    if ! command -v hashcat &> /dev/null; then
        echo -e "${RED}[!] hashcat is not installed. Dude, Install it with: sudo apt install hashcat${RESET}"
        missing=1
    else
        echo -e "${GREEN}[+] hashcat found${RESET}"
    fi

    # if any dependency is missing stop the tool
    if [ $missing -eq 1 ]; then
        echo -e "${RED}[!] Please Dude, install missing dependencies and try again!!.${RESET}"
        exit 1
    fi

    echo ""
}

# ---- SEPARATOR LINE ----
separator() {
    echo -e "${BLUE}------------------------------------------------------------${RESET}"
}

# ---- MAIN MENU ----
main_menu() {
    echo -e "${WHITE}  What do you want to do, Dude?${RESET}"
    echo ""
    echo -e "  ${GREEN}[1]${RESET} Identify a Hash"
    echo -e "  ${GREEN}[2]${RESET} Benchmark Your Machine"
    echo -e "  ${GREEN}[3]${RESET} Estimate Time to Crack (Brute Force)"
    echo -e "  ${GREEN}[4]${RESET} Crack a Hash with Wordlist"
    echo -e "  ${GREEN}[5]${RESET} Crack a Hash with Brute Force (no wordlist)"
    echo -e "  ${GREEN}[6]${RESET} Full Auto (Wordlist)    — Identify + Crack"
    echo -e "  ${GREEN}[7]${RESET} Full Auto (No Wordlist) — Identify + Estimate + Crack"
    echo -e "  ${RED}[0]${RESET} Exit"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read choice

    echo ""
    case $choice in
        1) identify_hash ;;
        2) benchmark_machine ;;
        3) estimate_time ;;
        4) crack_hash ;;
        5) brute_force ;;
        6) full_auto ;;
        7) full_auto_bruteforce ;;
        0) echo -e "${YELLOW}  See you later, Dude!${RESET}"; exit 0 ;;
        *) echo -e "${RED}  [!] Invalid choice, bruh!. Try again.${RESET}"; echo ""; main_menu ;;
    esac
}

# ============================================================
# OPTION 1 — IDENTIFY A HASH
# ============================================================
identify_hash() {
    separator
    echo -e "${WHITE}  [1] Hash Identification${RESET}"
    separator
    echo ""

    # ask the user to enter the hash
    echo -ne "${CYAN}  Enter the hash: ${RESET}"
    read hash_input

    echo ""
    echo -e "${YELLOW}  [*] Identifying hash...${RESET}"
    echo ""

    # count the length of the hash
    hash_length=${#hash_input}
    echo -e "${CYAN}  [*] Hash length: ${WHITE}$hash_length characters${RESET}"
    echo ""

    # predict most likely hash based on length and show other possibilities
    if [[ "$hash_input" == "\$2a\$"* || "$hash_input" == "\$2b\$"* ]]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}Bcrypt (mode 3200)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}Bcrypt variants${RESET}"
    elif [ "$hash_length" -eq 32 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}MD5 (mode 0)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}MD4 (mode 900), NTLM (mode 1000), LM (mode 3000)${RESET}"
    elif [ "$hash_length" -eq 40 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA1 (mode 100)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}MySQL4.1 (mode 300), RIPEMD-160 (mode 6000)${RESET}"
    elif [ "$hash_length" -eq 64 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA256 (mode 1400)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-256 (mode 17300), Keccak-256 (mode 17800)${RESET}"
    elif [ "$hash_length" -eq 96 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA384 (mode 10800)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-384 (mode 17400)${RESET}"
    elif [ "$hash_length" -eq 128 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA512 (mode 1700)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-512 (mode 17500), Whirlpool (mode 6100)${RESET}"
    else
        echo -e "${YELLOW}  [?] Unknown length — check full hashid results below${RESET}"
    fi

    echo ""
    separator
    echo -e "${YELLOW}  [*] Full hashid results:${RESET}"
    separator
    echo ""

    # run hashid with -m flag to show hashcat mode numbers
    hashid "$hash_input" -m

    separator
    echo ""

    # go back to menu after finishing
    back_to_menu
}

# ============================================================
# OPTION 2 — CRACK A HASH WITH WORDLIST
# ============================================================
crack_hash() {
    separator
    echo -e "${WHITE}  [4] Crack a Hash with Wordlist${RESET}"
    separator
    echo ""

    # ask for the hash to crack
    echo -ne "${CYAN}  Enter the hash to crack: ${RESET}"
    read hash_input

    echo ""

    # run hashid to show the user what type of hash it is and the mode number
    echo -e "${YELLOW}  [*] Identifying hash type...${RESET}"
    echo ""
    hashid "$hash_input" -m
    echo ""
    echo -e "${YELLOW}  [!] Multiple results shown? Pick using these hints:${RESET}"
    echo -e "${WHITE}     32 chars  = most likely MD5      (mode 0)${RESET}"
    echo -e "${WHITE}     40 chars  = most likely SHA1     (mode 100)${RESET}"
    echo -e "${WHITE}     64 chars  = most likely SHA256   (mode 1400)${RESET}"
    echo -e "${WHITE}     128 chars = most likely SHA512   (mode 1700)${RESET}"
    echo -e "${WHITE}     starts with \$2a\$ or \$2b\$ = Bcrypt (mode 3200)${RESET}"
    echo ""

    # ask the user to enter the hashcat mode number manually based on hashid output above
    echo -ne "${CYAN}  Enter the Hashcat mode number (from above): ${RESET}"
    read hash_mode

    echo ""

    # ask which wordlist to use
    echo -e "${WHITE}  Choose a wordlist:${RESET}"
    echo -e "  ${GREEN}[1]${RESET} Use rockyou.txt (default — /usr/share/wordlists/rockyou.txt)"
    echo -e "  ${GREEN}[2]${RESET} Enter a custom wordlist path"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read wordlist_choice

    echo ""

    # set wordlist path based on user choice
    if [ "$wordlist_choice" == "1" ]; then
        # default wordlist path on Kali Linux
        wordlist="/usr/share/wordlists/rockyou.txt"

        # check if rockyou.txt exists — on Kali it is compressed by default
        if [ ! -f "$wordlist" ]; then
            echo -e "${YELLOW}  [*] rockyou.txt not found. Trying to decompress...${RESET}"
            sudo gunzip /usr/share/wordlists/rockyou.txt.gz 2>/dev/null
            if [ ! -f "$wordlist" ]; then
                echo -e "${RED}  [!] rockyou.txt not found at $wordlist${RESET}"
                echo -ne "${CYAN}  Enter the full path to your wordlist: ${RESET}"
                read wordlist
            fi
        fi

    elif [ "$wordlist_choice" == "2" ]; then
        # user enters a custom wordlist path
        echo -ne "${CYAN}  Enter the absolute path to your wordlist: ${RESET}"
        read wordlist

        # check if the custom wordlist file actually exists
        if [ ! -f "$wordlist" ]; then
            echo -e "${RED}  [!] File not found: $wordlist${RESET}"
            echo ""
            back_to_menu
            return
        fi
    else
        echo -e "${RED}  [!] Invalid choice.${RESET}"
        back_to_menu
        return
    fi

    echo ""
    echo -e "${YELLOW}  [*] Starting Hashcat...${RESET}"
    echo -e "${YELLOW}  [*] Mode: $hash_mode | Wordlist: $wordlist${RESET}"
    separator
    echo ""

    # run hashcat in wordlist attack mode (-a 0)
    # -m = hash type mode number
    # -a 0 = attack mode 0 which is wordlist attack
    # --show flag at the end will display the cracked result if found
    hashcat -m "$hash_mode" -a 0 "$hash_input" "$wordlist"

    echo ""
    echo -e "${YELLOW}  [*] If cracked, showing result:${RESET}"
    echo ""

    # --show displays the cracked password if hashcat already cracked it before
    hashcat -m "$hash_mode" "$hash_input" --show

    echo ""
    separator
    echo ""
    back_to_menu
}

# ============================================================
# OPTION 3 — ESTIMATE TIME TO CRACK (BRUTE FORCE)
# ============================================================
estimate_time() {
    separator
    echo -e "${WHITE}  [3] Estimate Time to Crack (Brute Force)${RESET}"
    separator
    echo ""
    echo -e "${YELLOW}  [*] This estimates how long brute forcing a hash would take on your machine.${RESET}"
    echo ""

    # ask for the hash length (number of characters in the original password)
    echo -ne "${CYAN}  Enter the password length to estimate (e.g. 8): ${RESET}"
    read pass_length

    # ask which character set the password might use
    echo ""
    echo -e "${WHITE}  Choose a character set:${RESET}"
    echo -e "  ${GREEN}[1]${RESET} Lowercase only (a-z) — 26 characters"
    echo -e "  ${GREEN}[2]${RESET} Lowercase + Uppercase (a-z, A-Z) — 52 characters"
    echo -e "  ${GREEN}[3]${RESET} Lowercase + Uppercase + Numbers (a-z, A-Z, 0-9) — 62 characters"
    echo -e "  ${GREEN}[4]${RESET} All printable characters (a-z, A-Z, 0-9, symbols) — 95 characters"
    echo -e "  ${GREEN}[5]${RESET} Custom character set size"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read charset_choice

    # set charset size based on user selection
    case $charset_choice in
        1) charset_size=26 ;;
        2) charset_size=52 ;;
        3) charset_size=62 ;;
        4) charset_size=95 ;;
        5)
            echo -ne "${CYAN}  Enter custom character set size: ${RESET}"
            read charset_size
            ;;
        *)
            echo -e "${RED}  [!] Invalid choice. Using 62 (default).${RESET}"
            charset_size=62
            ;;
    esac

    echo ""

    # ask for the hash type to look up the cracking speed
    echo -ne "${CYAN}  Enter the hash algorithm name (e.g. MD5, SHA1, SHA256): ${RESET}"
    read hash_algo

    # ask for the cracking speed in MH/s — give user option to run benchmark now
    echo ""
    echo -e "${YELLOW}  [*] We need your machine cracking speed for $hash_algo in MH/s${RESET}"
    echo ""
    echo -e "${WHITE}  Do you know your MH/s value already?${RESET}"
    echo -e "  ${GREEN}[1]${RESET} Yes — I will enter it manually"
    echo -e "  ${GREEN}[2]${RESET} No  — Run benchmark now to get it automatically"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read mhs_choice

    echo ""

    if [ "$mhs_choice" == "2" ]; then
        # ask for the mode number so we can benchmark only that specific hash
        echo -ne "${CYAN}  Enter the Hashcat mode number for $hash_algo (e.g. 0 for MD5): ${RESET}"
        read bench_mode

        echo ""
        echo -e "${YELLOW}  [*] Running benchmark for mode $bench_mode only — will stop automatically...${RESET}"
        echo ""

        # run hashcat -b -m <mode> — benchmarks ONLY that one hash type and stops
        # this is much faster than running the full benchmark
        bench_output=$(hashcat -b -m "$bench_mode" 2>/dev/null)

        # extract the Speed line from the output
        # the speed line looks like: Speed.#01........:   315.4 MH/s
        speed_line=$(echo "$bench_output" | grep "Speed.#")

        echo -e "${GREEN}  [+] Benchmark result:${RESET}"
        echo -e "${WHITE}  $speed_line${RESET}"
        echo ""

        # extract the numeric speed value and unit (MH/s or kH/s or GH/s)
        # grep -oP = extract only the matching part using regex
        speed_value=$(echo "$speed_line" | grep -oP '[\d.]+(?=\s*(MH|kH|GH|TH)/s)')
        speed_unit=$(echo "$speed_line" | grep -oP '(MH|kH|GH|TH)(?=/s)')

        # convert everything to MH/s for consistent calculation
        if [ "$speed_unit" == "kH" ]; then
            # kH/s = thousands per second — divide by 1000 to get MH/s
            mhs_value=$(python3 -c "print(round($speed_value / 1000, 4))")
            echo -e "${CYAN}  [*] Speed: ${WHITE}$speed_value kH/s = $mhs_value MH/s${RESET}"
        elif [ "$speed_unit" == "GH" ]; then
            # GH/s = billions per second — multiply by 1000 to get MH/s
            mhs_value=$(python3 -c "print(round($speed_value * 1000, 4))")
            echo -e "${CYAN}  [*] Speed: ${WHITE}$speed_value GH/s = $mhs_value MH/s${RESET}"
        elif [ "$speed_unit" == "TH" ]; then
            # TH/s = trillions per second — multiply by 1,000,000 to get MH/s
            mhs_value=$(python3 -c "print(round($speed_value * 1000000, 4))")
            echo -e "${CYAN}  [*] Speed: ${WHITE}$speed_value TH/s = $mhs_value MH/s${RESET}"
        else
            # already in MH/s
            mhs_value="$speed_value"
            echo -e "${CYAN}  [*] Speed: ${WHITE}$mhs_value MH/s${RESET}"
        fi

        echo ""
    else
        # user already knows their MH/s value
        echo -ne "${CYAN}  Enter MH/s value: ${RESET}"
        read mhs_value
    fi

    echo ""
    echo -e "${YELLOW}  [*] Calculating...${RESET}"
    echo ""

    # calculate total number of guesses needed
    # charset_size ^ pass_length = total combinations
    # for example 62^8 = 218 trillion combinations
    total_guesses=$(python3 -c "print($charset_size ** $pass_length)")

    # convert MH/s to hashes per second
    # MH/s = Mega Hashes per second = millions of hashes per second
    # so we multiply by 1,000,000 to get hashes per second
    hashes_per_second=$(python3 -c "print($mhs_value * 1_000_000)")

    # calculate total seconds needed = total guesses / hashes per second
    total_seconds=$(python3 -c "print($total_guesses / $hashes_per_second)")

    # convert seconds into hours, minutes and seconds for readability
    hours=$(python3 -c "print(int($total_seconds // 3600))")
    minutes=$(python3 -c "print(int(($total_seconds % 3600) // 60))")
    seconds=$(python3 -c "print(int($total_seconds % 60))")
    days=$(python3 -c "print(int($total_seconds // 86400))")
    years=$(python3 -c "print(round($total_seconds / 31536000, 2))")

    # display the results clearly
    separator
    echo -e "${WHITE}  Results:${RESET}"
    separator
    echo -e "  ${CYAN}Hash Algorithm:${RESET}     $hash_algo"
    echo -e "  ${CYAN}Password Length:${RESET}    $pass_length characters"
    echo -e "  ${CYAN}Character Set Size:${RESET} $charset_size"
    echo -e "  ${CYAN}Total Combinations:${RESET} $total_guesses"
    echo -e "  ${CYAN}Cracking Speed:${RESET}     $mhs_value MH/s"
    echo ""
    echo -e "  ${GREEN}Estimated Time to Crack (worst case):${RESET}"
    echo -e "  ${WHITE}  → $years years${RESET}"
    echo -e "  ${WHITE}  → $days days${RESET}"
    echo -e "  ${WHITE}  → $hours hours, $minutes minutes, $seconds seconds${RESET}"
    separator
    echo ""

    back_to_menu
}

# ============================================================
# OPTION 4 — BENCHMARK YOUR MACHINE
# ============================================================
benchmark_machine() {
    separator
    echo -e "${WHITE}  [2] Machine Benchmark${RESET}"
    separator
    echo ""
    echo -e "${YELLOW}  [*] Running Hashcat benchmark — this may take a few minutes...${RESET}"
    echo -e "${YELLOW}  [*] Look for MH/s values next to each hash algorithm.${RESET}"
    echo ""

    # hashcat -b runs a benchmark test on all supported hash types
    # it shows how many millions of hashes per second your machine can crack for each type
    hashcat -b

    echo ""
    separator
    echo -e "${WHITE}  [*] Use the MH/s values above in Options 3 or 4 to estimate cracking time.${RESET}"
    separator
    echo ""

    back_to_menu
}

# ============================================================
# OPTION 5 — FULL AUTO MODE
# ============================================================
full_auto() {
    separator
    echo -e "${WHITE}  [6] Full Auto (Wordlist) — Identify + Crack${RESET}"
    separator
    echo ""

    # ask for the hash
    echo -ne "${CYAN}  Enter the hash: ${RESET}"
    read hash_input

    echo ""

    # step 1 — identify the hash
    echo -e "${YELLOW}  [*] Step 1: Identifying hash...${RESET}"
    echo ""

    hash_length=${#hash_input}
    echo -e "${CYAN}  [*] Hash length: ${WHITE}$hash_length characters${RESET}"
    echo ""
    echo -e "${YELLOW}  [!] Note: This is a prediction — hashid cannot be 100% sure${RESET}"
    if [[ "$hash_input" == '$2a$'* || "$hash_input" == '$2b$'* ]]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}Bcrypt (mode 3200)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}Bcrypt variants${RESET}"
    elif [ "$hash_length" -eq 32 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}MD5 (mode 0)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}MD4 (mode 900), NTLM (mode 1000), LM (mode 3000)${RESET}"
    elif [ "$hash_length" -eq 40 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA1 (mode 100)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}MySQL4.1 (mode 300), RIPEMD-160 (mode 6000)${RESET}"
    elif [ "$hash_length" -eq 64 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA256 (mode 1400)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-256 (mode 17300), Keccak-256 (mode 17800)${RESET}"
    elif [ "$hash_length" -eq 96 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA384 (mode 10800)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-384 (mode 17400)${RESET}"
    elif [ "$hash_length" -eq 128 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA512 (mode 1700)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-512 (mode 17500), Whirlpool (mode 6100)${RESET}"
    else
        echo -e "${YELLOW}  [?] Unknown length — check full hashid results below${RESET}"
    fi

    echo ""
    separator
    echo -e "${YELLOW}  [*] Full hashid results:${RESET}"
    separator
    echo ""
    hashid "$hash_input" -m
    echo ""

    # ask user to pick the mode from the identification output
    echo -ne "${CYAN}  Enter the Hashcat mode number (from above): ${RESET}"
    read hash_mode

    echo ""

    # step 2 — try to crack with wordlist
    echo -e "${YELLOW}  [*] Step 2: Attempting to crack with wordlist...${RESET}"
    echo ""

    echo -e "${WHITE}  Choose a wordlist:${RESET}"
    echo -e "  ${GREEN}[1]${RESET} rockyou.txt (default)"
    echo -e "  ${GREEN}[2]${RESET} Custom wordlist path"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read wordlist_choice

    if [ "$wordlist_choice" == "1" ]; then
        wordlist="/usr/share/wordlists/rockyou.txt"
        if [ ! -f "$wordlist" ]; then
            sudo gunzip /usr/share/wordlists/rockyou.txt.gz 2>/dev/null
        fi
    else
        echo -ne "${CYAN}  Enter the absolute path to your wordlist: ${RESET}"
        read wordlist
    fi

    echo ""
    # run hashcat with wordlist attack
    hashcat -m "$hash_mode" -a 0 "$hash_input" "$wordlist"

    echo ""
    echo -e "${YELLOW}  [*] Cracked result (if found):${RESET}"
    hashcat -m "$hash_mode" "$hash_input" --show
    echo ""

    # step 3 — estimate brute force time
    echo -e "${YELLOW}  [*] Step 3: Estimating brute force time...${RESET}"
    echo ""

    echo -ne "${CYAN}  Enter the password length to estimate: ${RESET}"
    read pass_length

    echo -ne "${CYAN}  Enter character set size (62 = a-z,A-Z,0-9): ${RESET}"
    read charset_size

    echo -ne "${CYAN}  Enter your machine's MH/s for this hash type (run option 4 to find out): ${RESET}"
    read mhs_value

    # calculate everything
    total_guesses=$(python3 -c "print($charset_size ** $pass_length)")
    hashes_per_second=$(python3 -c "print($mhs_value * 1_000_000)")
    total_seconds=$(python3 -c "print($total_guesses / $hashes_per_second)")
    hours=$(python3 -c "print(int($total_seconds // 3600))")
    minutes=$(python3 -c "print(int(($total_seconds % 3600) // 60))")
    seconds=$(python3 -c "print(int($total_seconds % 60))")
    days=$(python3 -c "print(int($total_seconds // 86400))")
    years=$(python3 -c "print(round($total_seconds / 31536000, 2))")

    echo ""
    separator
    echo -e "${WHITE}  Full Auto Results:${RESET}"
    separator
    echo -e "  ${CYAN}Hash:${RESET}               $hash_input"
    echo -e "  ${CYAN}Mode:${RESET}               $hash_mode"
    echo -e "  ${CYAN}Password Length:${RESET}    $pass_length"
    echo -e "  ${CYAN}Character Set:${RESET}      $charset_size"
    echo -e "  ${CYAN}Total Combinations:${RESET} $total_guesses"
    echo -e "  ${CYAN}Cracking Speed:${RESET}     $mhs_value MH/s"
    echo ""
    echo -e "  ${GREEN}Estimated Brute Force Time (worst case):${RESET}"
    echo -e "  ${WHITE}  → $years years${RESET}"
    echo -e "  ${WHITE}  → $days days${RESET}"
    echo -e "  ${WHITE}  → $hours hours, $minutes minutes, $seconds seconds${RESET}"
    separator
    echo ""

    back_to_menu
}

# ============================================================
# OPTION 6 — CRACK A HASH WITH BRUTE FORCE (NO WORDLIST)
# ============================================================
brute_force() {
    separator
    echo -e "${WHITE}  [5] Crack a Hash with Brute Force (no wordlist)${RESET}"
    separator
    echo ""
    echo -e "${YELLOW}  [*] Brute force tries every possible combination automatically — no wordlist needed.${RESET}"
    echo -e "${YELLOW}  [*] Best for short passwords. Very slow for long ones.${RESET}"
    echo ""

    # ask for the hash to crack
    echo -ne "${CYAN}  Enter the hash to crack: ${RESET}"
    read hash_input

    echo ""

    # identify the hash first
    echo -e "${YELLOW}  [*] Identifying hash type...${RESET}"
    echo ""

    # count length and show prediction
    hash_length=${#hash_input}
    echo -e "${CYAN}  [*] Hash length: ${WHITE}$hash_length characters${RESET}"
    echo ""

    if [[ "$hash_input" == "\$2a\$"* || "$hash_input" == "\$2b\$"* ]]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}Bcrypt (mode 3200)${RESET}"
    elif [ "$hash_length" -eq 32 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}MD5 (mode 0)${RESET}"
    elif [ "$hash_length" -eq 40 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA1 (mode 100)${RESET}"
    elif [ "$hash_length" -eq 64 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA256 (mode 1400)${RESET}"
    elif [ "$hash_length" -eq 128 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA512 (mode 1700)${RESET}"
    fi

    echo ""
    hashid "$hash_input" -m
    echo ""

    # ask for the hashcat mode number
    echo -ne "${CYAN}  Enter the Hashcat mode number (from above): ${RESET}"
    read hash_mode

    echo ""

    # ask for password length to try
    echo -ne "${CYAN}  Enter the max password length to try (e.g. 8): ${RESET}"
    read pass_length

    echo ""

    # ask which character set to use
    echo -e "${WHITE}  Choose a character set to brute force with:${RESET}"
    echo -e "  ${GREEN}[1]${RESET} Digits only          (?d) — 0-9"
    echo -e "  ${GREEN}[2]${RESET} Lowercase only        (?l) — a-z"
    echo -e "  ${GREEN}[3]${RESET} Lowercase + Uppercase (?u?l) — a-z A-Z"
    echo -e "  ${GREEN}[4]${RESET} Letters + Numbers     (?a without symbols)"
    echo -e "  ${GREEN}[5]${RESET} All characters        (?a) — letters + numbers + symbols"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read mask_choice

    # build the mask string based on password length and charset
    # each character position in the password gets one mask symbol
    case $mask_choice in
        1) mask_char="?d" ;;
        2) mask_char="?l" ;;
        3) mask_char="?u?l" ;;
        4) mask_char="?a" ;;
        5) mask_char="?a" ;;
        *) mask_char="?a" ;;
    esac

    # build the full mask by repeating the mask character for each position
    # for example password length 4 with ?d gives: ?d?d?d?d
    mask=""
    for ((i=1; i<=pass_length; i++)); do
        mask="${mask}${mask_char}"
    done

    echo ""
    echo -e "${YELLOW}  [*] Starting Hashcat brute force...${RESET}"
    echo -e "${YELLOW}  [*] Mode: $hash_mode | Mask: $mask${RESET}"
    echo -e "${YELLOW}  [*] This may take a long time depending on password length.${RESET}"
    separator
    echo ""

    # run hashcat with brute force attack
    # -a 3 = mask/brute force attack mode
    # the mask tells hashcat what characters to try at each position
    hashcat -m "$hash_mode" -a 3 "$hash_input" "$mask"

    echo ""
    echo -e "${YELLOW}  [*] Cracked result (if found):${RESET}"
    echo ""

    # --show displays the cracked password if found
    hashcat -m "$hash_mode" "$hash_input" --show

    echo ""
    separator
    echo ""
    back_to_menu
}


# ============================================================
# OPTION 4 — ESTIMATE TIME TO CRACK (BRUTE FORCE — NO WORDLIST)
# ============================================================
estimate_time_nowordlist() {
    separator
    echo -e "${WHITE}  [3] Estimate Time to Crack (Brute Force)${RESET}"
    separator
    echo ""
    echo -e "${YELLOW}  [*] Brute force tries every possible combination — guaranteed to crack eventually.${RESET}"
    echo -e "${YELLOW}  [*] No wordlist needed — but can take very long for complex passwords.${RESET}"
    echo ""

    echo -ne "${CYAN}  Enter the password length to estimate (e.g. 8): ${RESET}"
    read pass_length

    echo ""
    echo -e "${WHITE}  Choose a character set:${RESET}"
    echo -e "  ${GREEN}[1]${RESET} Lowercase only (a-z) — 26 characters"
    echo -e "  ${GREEN}[2]${RESET} Lowercase + Uppercase (a-z, A-Z) — 52 characters"
    echo -e "  ${GREEN}[3]${RESET} Lowercase + Uppercase + Numbers (a-z, A-Z, 0-9) — 62 characters"
    echo -e "  ${GREEN}[4]${RESET} All printable characters (a-z, A-Z, 0-9, symbols) — 95 characters"
    echo -e "  ${GREEN}[5]${RESET} Custom character set size"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read charset_choice

    case $charset_choice in
        1) charset_size=26 ;;
        2) charset_size=52 ;;
        3) charset_size=62 ;;
        4) charset_size=95 ;;
        5)
            echo -ne "${CYAN}  Enter custom character set size: ${RESET}"
            read charset_size
            ;;
        *)
            echo -e "${RED}  [!] Invalid choice. Using 62 (default).${RESET}"
            charset_size=62
            ;;
    esac

    echo ""
    echo -ne "${CYAN}  Enter the hash algorithm name (e.g. MD5, SHA1, SHA256): ${RESET}"
    read hash_algo

    echo ""
    echo -e "${YELLOW}  [*] We need your machine cracking speed for $hash_algo in MH/s${RESET}"
    echo ""
    echo -e "${WHITE}  Do you know your MH/s value already?${RESET}"
    echo -e "  ${GREEN}[1]${RESET} Yes — I will enter it manually"
    echo -e "  ${GREEN}[2]${RESET} No  — Run benchmark now to get it automatically"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read mhs_choice

    echo ""

    if [ "$mhs_choice" == "2" ]; then
        # ask for the mode number so we can benchmark only that specific hash
        echo -ne "${CYAN}  Enter the Hashcat mode number for $hash_algo (e.g. 0 for MD5): ${RESET}"
        read bench_mode

        echo ""
        echo -e "${YELLOW}  [*] Running benchmark for mode $bench_mode only — will stop automatically...${RESET}"
        echo ""

        # run hashcat -b -m <mode> — benchmarks ONLY that one hash type and stops
        # this is much faster than running the full benchmark
        bench_output=$(hashcat -b -m "$bench_mode" 2>/dev/null)

        # extract the Speed line from the output
        # the speed line looks like: Speed.#01........:   315.4 MH/s
        speed_line=$(echo "$bench_output" | grep "Speed.#")

        echo -e "${GREEN}  [+] Benchmark result:${RESET}"
        echo -e "${WHITE}  $speed_line${RESET}"
        echo ""

        # extract the numeric speed value and unit (MH/s or kH/s or GH/s)
        # grep -oP = extract only the matching part using regex
        speed_value=$(echo "$speed_line" | grep -oP '[\d.]+(?=\s*(MH|kH|GH|TH)/s)')
        speed_unit=$(echo "$speed_line" | grep -oP '(MH|kH|GH|TH)(?=/s)')

        # convert everything to MH/s for consistent calculation
        if [ "$speed_unit" == "kH" ]; then
            # kH/s = thousands per second — divide by 1000 to get MH/s
            mhs_value=$(python3 -c "print(round($speed_value / 1000, 4))")
            echo -e "${CYAN}  [*] Speed: ${WHITE}$speed_value kH/s = $mhs_value MH/s${RESET}"
        elif [ "$speed_unit" == "GH" ]; then
            # GH/s = billions per second — multiply by 1000 to get MH/s
            mhs_value=$(python3 -c "print(round($speed_value * 1000, 4))")
            echo -e "${CYAN}  [*] Speed: ${WHITE}$speed_value GH/s = $mhs_value MH/s${RESET}"
        elif [ "$speed_unit" == "TH" ]; then
            # TH/s = trillions per second — multiply by 1,000,000 to get MH/s
            mhs_value=$(python3 -c "print(round($speed_value * 1000000, 4))")
            echo -e "${CYAN}  [*] Speed: ${WHITE}$speed_value TH/s = $mhs_value MH/s${RESET}"
        else
            # already in MH/s
            mhs_value="$speed_value"
            echo -e "${CYAN}  [*] Speed: ${WHITE}$mhs_value MH/s${RESET}"
        fi

        echo ""
    else
        # user already knows their MH/s value
        echo -ne "${CYAN}  Enter MH/s value: ${RESET}"
        read mhs_value
    fi

    echo ""
    echo -e "${YELLOW}  [*] Calculating...${RESET}"
    echo ""

    total_guesses=$(python3 -c "print($charset_size ** $pass_length)")
    hashes_per_second=$(python3 -c "print($mhs_value * 1_000_000)")
    total_seconds=$(python3 -c "print($total_guesses / $hashes_per_second)")
    hours=$(python3 -c "print(int($total_seconds // 3600))")
    minutes=$(python3 -c "print(int(($total_seconds % 3600) // 60))")
    seconds=$(python3 -c "print(int($total_seconds % 60))")
    days=$(python3 -c "print(int($total_seconds // 86400))")
    years=$(python3 -c "print(round($total_seconds / 31536000, 2))")

    separator
    echo -e "${WHITE}  Results (Brute Force — No Wordlist):${RESET}"
    separator
    echo -e "  ${CYAN}Hash Algorithm:${RESET}     $hash_algo"
    echo -e "  ${CYAN}Password Length:${RESET}    $pass_length characters"
    echo -e "  ${CYAN}Character Set Size:${RESET} $charset_size"
    echo -e "  ${CYAN}Total Combinations:${RESET} $total_guesses"
    echo -e "  ${CYAN}Cracking Speed:${RESET}     $mhs_value MH/s"
    echo ""
    echo -e "  ${GREEN}Estimated Time to Crack (worst case):${RESET}"
    echo -e "  ${WHITE}  → $years years${RESET}"
    echo -e "  ${WHITE}  → $days days${RESET}"
    echo -e "  ${WHITE}  → $hours hours, $minutes minutes, $seconds seconds${RESET}"
    separator
    echo ""

    back_to_menu
}

# ============================================================
# OPTION 8 — FULL AUTO (NO WORDLIST) — IDENTIFY + ESTIMATE + CRACK
# ============================================================
full_auto_bruteforce() {
    separator
    echo -e "${WHITE}  [7] Full Auto (No Wordlist) — Identify + Estimate + Crack${RESET}"
    separator
    echo ""

    echo -ne "${CYAN}  Enter the hash: ${RESET}"
    read hash_input

    echo ""

    # step 1 — identify with most likely prediction
    echo -e "${YELLOW}  [*] Step 1: Identifying hash...${RESET}"
    echo ""

    hash_length=${#hash_input}
    echo -e "${CYAN}  [*] Hash length: ${WHITE}$hash_length characters${RESET}"
    echo ""
    echo -e "${YELLOW}  [!] Note: This is a prediction — hashid cannot be 100% sure${RESET}"
    if [[ "$hash_input" == '$2a$'* || "$hash_input" == '$2b$'* ]]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}Bcrypt (mode 3200)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}Bcrypt variants${RESET}"
    elif [ "$hash_length" -eq 32 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}MD5 (mode 0)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}MD4 (mode 900), NTLM (mode 1000), LM (mode 3000)${RESET}"
    elif [ "$hash_length" -eq 40 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA1 (mode 100)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}MySQL4.1 (mode 300), RIPEMD-160 (mode 6000)${RESET}"
    elif [ "$hash_length" -eq 64 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA256 (mode 1400)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-256 (mode 17300), Keccak-256 (mode 17800)${RESET}"
    elif [ "$hash_length" -eq 96 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA384 (mode 10800)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-384 (mode 17400)${RESET}"
    elif [ "$hash_length" -eq 128 ]; then
        echo -e "${GREEN}  [+] Most likely: ${WHITE}SHA512 (mode 1700)${RESET}"
        echo -e "${YELLOW}  [?] Could also be: ${WHITE}SHA3-512 (mode 17500), Whirlpool (mode 6100)${RESET}"
    else
        echo -e "${YELLOW}  [?] Unknown length — check full hashid results below${RESET}"
    fi

    echo ""
    separator
    echo -e "${YELLOW}  [*] Full hashid results:${RESET}"
    separator
    echo ""
    hashid "$hash_input" -m
    echo ""

    echo -ne "${CYAN}  Enter the Hashcat mode number (from above): ${RESET}"
    read hash_mode

    echo ""

    # step 2 — estimate time
    echo -e "${YELLOW}  [*] Step 2: Estimating brute force time...${RESET}"
    echo ""

    echo -ne "${CYAN}  Enter the password length to estimate: ${RESET}"
    read pass_length

    echo -ne "${CYAN}  Enter character set size (62 = a-z,A-Z,0-9): ${RESET}"
    read charset_size

    echo -ne "${CYAN}  Enter your machine MH/s for this hash (run option 2 to benchmark): ${RESET}"
    read mhs_value

    total_guesses=$(python3 -c "print($charset_size ** $pass_length)")
    hashes_per_second=$(python3 -c "print($mhs_value * 1_000_000)")
    total_seconds=$(python3 -c "print($total_guesses / $hashes_per_second)")
    hours=$(python3 -c "print(int($total_seconds // 3600))")
    minutes=$(python3 -c "print(int(($total_seconds % 3600) // 60))")
    seconds=$(python3 -c "print(int($total_seconds % 60))")
    days=$(python3 -c "print(int($total_seconds // 86400))")
    years=$(python3 -c "print(round($total_seconds / 31536000, 2))")

    echo ""
    separator
    echo -e "${WHITE}  Estimated Brute Force Time (worst case):${RESET}"
    separator
    echo -e "  ${WHITE}  → $years years / $days days / $hours hours, $minutes minutes, $seconds seconds${RESET}"
    separator
    echo ""

    # step 3 — crack with brute force
    echo -e "${YELLOW}  [*] Step 3: Starting brute force crack...${RESET}"
    echo ""

    echo -e "${WHITE}  Choose a character set to brute force with:${RESET}"
    echo -e "  ${GREEN}[1]${RESET} Digits only   (?d) — 0-9"
    echo -e "  ${GREEN}[2]${RESET} Lowercase     (?l) — a-z"
    echo -e "  ${GREEN}[3]${RESET} Lower+Upper   (?u?l) — a-z A-Z"
    echo -e "  ${GREEN}[4]${RESET} All chars     (?a) — letters + numbers + symbols"
    echo ""
    echo -ne "${CYAN}  Enter your choice: ${RESET}"
    read mask_choice

    case $mask_choice in
        1) mask_char="?d" ;;
        2) mask_char="?l" ;;
        3) mask_char="?u?l" ;;
        4) mask_char="?a" ;;
        *) mask_char="?a" ;;
    esac

    mask=""
    for ((i=1; i<=pass_length; i++)); do
        mask="${mask}${mask_char}"
    done

    echo ""
    echo -e "${YELLOW}  [*] Running: hashcat -m $hash_mode -a 3 | Mask: $mask${RESET}"
    echo -e "${YELLOW}  [*] This may take a long time depending on password length.${RESET}"
    separator
    echo ""

    hashcat -m "$hash_mode" -a 3 "$hash_input" "$mask"

    echo ""
    echo -e "${YELLOW}  [*] Cracked result (if found):${RESET}"
    echo ""
    hashcat -m "$hash_mode" "$hash_input" --show

    echo ""
    separator
    echo ""

    back_to_menu
}

# ---- BACK TO MENU ----
back_to_menu() {
    echo -ne "${CYAN}  Press Enter to go back to the main menu...${RESET}"
    read
    echo ""
    main_menu
}

# ============================================================
# ENTRY POINT — script starts here
# ============================================================

# clear the screen for a clean start
clear

# show the banner
banner

# check that hashid and hashcat are installed before doing anything
check_dependencies

# show the main menu
main_menu
