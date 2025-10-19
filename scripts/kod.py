import os
import json
import hashlib

def calculate_checksum(file_path):
    """Vypočítá kontrolní součet souboru (MD5)."""
    hasher = hashlib.md5()
    try:
        with open(file_path, 'rb') as f:
            while chunk := f.read(4096):
                hasher.update(chunk)
        return hasher.hexdigest()
    except Exception as e:
        print(f"Chyba při výpočtu checksum pro soubor {file_path}: {e}")
        return None # Vrátí None v případě chyby čtení souboru

def get_language_by_extension(file_extension):
    """Určí programovací jazyk podle přípony souboru."""
    # Mapování přípon na programovací jazyky
    extension_map = {
        # Webové technologie
        '.html': 'HTML',
        '.htm': 'HTML',
        '.css': 'CSS',
        '.js': 'JavaScript',
        '.ts': 'TypeScript',
        '.jsx': 'React JSX',
        '.tsx': 'React TypeScript',
        
        # Serverové jazyky
        '.php': 'PHP',
        '.py': 'Python',
        '.rb': 'Ruby',
        '.java': 'Java',
        '.cs': 'C#',
        '.go': 'Go',
        '.rs': 'Rust',
        
        # Game development
        '.gd': 'GDScript',
        '.lua': 'Lua',
        '.unity': 'Unity C#',
        
        # Mobile
        '.swift': 'Swift',
        '.kt': 'Kotlin',
        '.dart': 'Dart',
        
        # Low-level
        '.c': 'C',
        '.cpp': 'C++',
        '.h': 'C/C++ Header',
        '.hpp': 'C++ Header',
        
        # Data/Config
        '.json': 'JSON',
        '.xml': 'XML',
        '.yaml': 'YAML',
        '.yml': 'YAML',
        '.toml': 'TOML',
        '.csv': 'CSV',
        
        # Shell/Scripts
        '.sh': 'Shell',
        '.bat': 'Batch',
        '.ps1': 'PowerShell',
        
        # Další
        '.sql': 'SQL',
        '.md': 'Markdown',
        '.r': 'R',
        '.scala': 'Scala',
        '.pl': 'Perl',
    }
    
    # Vrátíme jazyk podle přípony nebo "Unknown" pokud není v mapování
    return extension_map.get(file_extension.lower(), "Neznámý")

def collect_files(directory="."):
    """Projde všechny soubory a podsložky, sbírá data zdrojových kódů a vrátí je ve formátu JSON."""
    files_data = []
    # Soubory, které mají být zcela ignorovány (podle relativní cesty)
    ignored_files = ["kod.py", "kodz.py", "kody.txt"]
    # Přípony souborů, které mají být ignorovány
    ignored_extensions = ['.uid', '.exe', '.dll', '.so', '.dylib', '.obj', '.o', '.bin', '.dat', 
                         '.pdb', '.log', '.db', '.sqlite', '.sqlite3', '.jpg', '.jpeg', '.png', 
                         '.gif', '.bmp', '.tiff', '.mp3', '.mp4', '.wav', '.avi', '.mov', '.zip', 
                         '.tar', '.gz', '.7z', '.rar', '.pdf', '.doc', '.docx', '.xls', '.xlsx', 
                         '.ppt', '.pptx']
    
    # Přípony souborů, které považujeme za zdrojové kódy
    code_extensions = ['.py', '.js', '.html', '.htm', '.css', '.java', '.cpp', '.c', '.h', '.cs', 
                      '.php', '.rb', '.go', '.ts', '.swift', '.kt', '.rs', '.scala', '.sh', '.bash',
                      '.ps1', '.bat', '.pl', '.lua', '.gd', '.r', '.dart', '.jsx', '.tsx', '.vue',
                      '.sql', '.xml', '.json', '.yaml', '.yml', '.toml', '.md', '.cfg', '.ini']

    print(f"Prohledávám adresář: {os.path.abspath(directory)}")
    print(f"Ignoruji specifické soubory: {ignored_files}")
    print(f"Ignoruji přípony: {ignored_extensions}")
    print(f"Hledám soubory s příponami kódu: {code_extensions}")

    for root, _, files in os.walk(directory):
        for filename in files:
            file_path = os.path.join(root, filename)
            relative_path = os.path.relpath(file_path, directory)
            _, file_extension = os.path.splitext(filename)

            # Zkontrolujeme, zda soubor končí některou z ignorovaných přípon
            should_ignore_extension = any(filename.endswith(ext) for ext in ignored_extensions)
            # Zkontrolujeme, zda soubor má příponu zdrojového kódu
            is_code_file = any(filename.endswith(ext) for ext in code_extensions)

            # Zkontrolujeme, zda je soubor na seznamu specificky ignorovaných
            # nebo má ignorovanou příponu nebo není souborem kódu
            if relative_path in ignored_files or should_ignore_extension or not is_code_file:
                print(f" - Ignoruji: {relative_path}")
                continue # Přeskočíme tento soubor a pokračujeme dalším

            # Pokud soubor není ignorován, zpracujeme ho
            print(f" + Zpracovávám: {relative_path}")
            content = None
            checksum = calculate_checksum(file_path)

            # Pokud se nepodařilo vypočítat checksum (např. chyba oprávnění), přeskočíme
            if checksum is None:
                continue

            try:
                # Pokus o otevření a přečtení jako textový soubor UTF-8
                with open(file_path, 'r', encoding='utf-8') as f:
                    content = f.read()
            except UnicodeDecodeError:
                # Zkusíme jiná kódování, pokud UTF-8 selže
                encodings = ['latin1', 'cp1250', 'iso-8859-2']
                for encoding in encodings:
                    try:
                        with open(file_path, 'r', encoding=encoding) as f:
                            content = f.read()
                            print(f"   * Soubor {relative_path} byl úspěšně přečten s kódováním {encoding}")
                            break
                    except UnicodeDecodeError:
                        continue
                
                if content is None:
                    print(f"   ! Soubor {relative_path} nelze přečíst s dostupnými kódováními, obsah nebude uložen.")
            except Exception as e:
                # Jiná chyba při čtení obsahu
                print(f"   ! Chyba při čtení obsahu souboru {relative_path}: {e}")
                content = None # Nastavíme obsah na None i v případě jiné chyby čtení

            # Pokud máme obsah, přidáme soubor do výsledků
            if content is not None:
                # Určíme jazyk podle přípony
                language = get_language_by_extension(file_extension)
                
                # Přidáme data souboru
                files_data.append({
                    "cesta": relative_path.replace("\\", "/"), # Zajistí použití lomítek i na Windows
                    "jazyk": language,
                    "pripona": file_extension,
                    "obsah": content,
                    "checksum": checksum
                })

    print(f"Nalezeno a zpracováno {len(files_data)} souborů kódu.")
    return files_data

def format_file_records(files_data):
    """Formátuje záznamy souborů pro výstupní JSON."""
    file_records = []
    for file in files_data:
        file_record = {
            "cesta": file["cesta"],
            "jazyk": file["jazyk"],
            "pripona": file["pripona"],
            "checksum": file["checksum"],
            "kod": file["obsah"]
        }
        file_records.append(file_record)
    return file_records

def get_sanitized_filename(filenames):
    """Vytvoří bezpečný název souboru z názvů zdrojových souborů."""
    if not filenames:
        return "kody"
    
    # Vezmeme první soubor a případně přidáme počet dalších souborů
    base_name = os.path.splitext(os.path.basename(filenames[0]))[0]
    if len(filenames) > 1:
        base_name += f"_a_dalsi_{len(filenames) - 1}"
    
    # Odstraníme neplatné znaky pro název souboru
    invalid_chars = '<>:"/\\|?*'
    for char in invalid_chars:
        base_name = base_name.replace(char, '_')
    
    # Omezíme délku názvu
    if len(base_name) > 50:
        base_name = base_name[:47] + "..."
    
    return base_name

def split_files_into_chunks(files_data, max_file_size_kb=80):
    """Rozdělí seznam souborů do menších skupin podle velikosti."""
    chunks = []
    current_chunk = []
    current_size_kb = 0
    
    # Odhadovaná velikost metadat a struktury JSON na soubor (v KB)
    metadata_size_kb = 1
    
    for file in files_data:
        # Odhadovaná velikost tohoto souboru v KB (kód + metadata)
        file_size_kb = (len(file["obsah"]) / 1024) + 0.5  # Přidáme 0.5KB na metadata souboru
        
        # Pokud by přidání tohoto souboru překročilo max. velikost a chunk není prázdný,
        # uložíme současný chunk a začneme nový
        if current_size_kb + file_size_kb > max_file_size_kb - metadata_size_kb and current_chunk:
            chunks.append(current_chunk)
            current_chunk = []
            current_size_kb = 0
        
        # Přidáme soubor do aktuálního chunku
        current_chunk.append(file)
        current_size_kb += file_size_kb
    
    # Přidáme poslední chunk, pokud obsahuje nějaké soubory
    if current_chunk:
        chunks.append(current_chunk)
    
    return chunks

def load_existing_files(output_dir):
    """Načte existující soubory s kódy a vrátí strukturu s checksums."""
    existing_files = {}
    
    # Kontrola, zda existuje indexový soubor
    index_path = os.path.join(output_dir, "kody_index.json")
    if not os.path.exists(index_path):
        return existing_files
    
    try:
        # Načtení indexového souboru
        with open(index_path, 'r', encoding='utf-8') as f:
            index_data = json.load(f)
        
        # Procházení všech souborů v indexu
        for file_entry in index_data["soubory"]:
            json_file_path = os.path.join(output_dir, file_entry["nazev_souboru"])
            
            # Kontrola, zda soubor existuje
            if os.path.exists(json_file_path):
                try:
                    # Načtení dat z JSON souboru
                    with open(json_file_path, 'r', encoding='utf-8') as f:
                        json_data = json.load(f)
                    
                    # Procházení souborů v JSON
                    for file in json_data["soubory"]:
                        existing_files[file["cesta"]] = {
                            "checksum": file["checksum"],
                            "json_file": file_entry["nazev_souboru"]
                        }
                except Exception as e:
                    print(f"Chyba při načítání existujícího souboru {json_file_path}: {e}")
                    
    except Exception as e:
        print(f"Chyba při načítání indexu {index_path}: {e}")
    
    return existing_files

def create_output_files(files_data, output_dir=".", create_txt=True):
    """Vytvoří více výstupních souborů s obsahem zdrojových kódů a textový soubor s kódy."""
    # Vytvoříme adresář pro výstupní soubory, pokud neexistuje
    os.makedirs(output_dir, exist_ok=True)
    
    # Načteme existující soubory pro porovnání
    existing_files = load_existing_files(output_dir)
    
    # Sledujeme, které soubory byly aktualizovány
    updated_files = []
    
    # Maximální velikost souboru v kilobajtech
    max_file_size_kb = 80
    
    # Rozdělíme soubory do menších skupin
    file_chunks = split_files_into_chunks(files_data, max_file_size_kb)
    
    # Pro každou skupinu vytvoříme samostatný výstupní soubor
    for i, chunk in enumerate(file_chunks):
        # Formátujeme data pro tuto skupinu
        file_records = format_file_records(chunk)
        
        # Vytvoříme metadata
        formatted_output = {
            "metadata": {
                "pocet_souboru": len(chunk),
                "soubor_cislo": i + 1,
                "celkem_souboru": len(file_chunks),
                "verze": "1.0"
            },
            "soubory": file_records
        }
        
        # Vytvoříme název souboru na základě obsažených souborů
        chunk_filenames = [file["cesta"] for file in chunk]
        base_filename = get_sanitized_filename(chunk_filenames)
        output_filename = f"{base_filename}_cast{i+1}.json"
        output_path = os.path.join(output_dir, output_filename)
        
        # Zkontrolujeme, které soubory byly aktualizovány
        for file in chunk:
            if file["cesta"] in existing_files:
                if file["checksum"] != existing_files[file["cesta"]]["checksum"]:
                    updated_files.append({
                        "cesta": file["cesta"],
                        "old_json": existing_files[file["cesta"]]["json_file"],
                        "new_json": output_filename
                    })
        
        # Zapíšeme data do souboru
        try:
            with open(output_path, 'w', encoding='utf-8') as f:
                json.dump(formatted_output, f, ensure_ascii=False, indent=2)
            print(f"Vytvořen soubor {output_filename} s {len(chunk)} kódy ({i+1}/{len(file_chunks)})")
        except Exception as e:
            print(f"Chyba při zápisu do souboru {output_filename}: {e}")
    
    # Vytvoříme indexový soubor obsahující seznam všech vygenerovaných souborů
    create_index_file(file_chunks, output_dir)
    
    # Vytvoříme textový soubor se seznamem souborů
    if create_txt:
        create_txt_file(files_data, updated_files, output_dir)
    
    # Vypíšeme, které soubory byly aktualizovány
    if updated_files:
        print("\nAktualizované soubory:")
        for file in updated_files:
            print(f" * {file['cesta']} (ze souboru {file['old_json']} do {file['new_json']})")
    else:
        print("\nŽádné soubory nebyly aktualizovány.")
    
    return len(file_chunks)

def create_txt_file(files_data, updated_files, output_dir="."):
    """Vytvoří textový soubor se seznamem všech souborů a aktualizací, včetně obsahu kódu."""
    output_path = os.path.join(output_dir, "kody.txt")
    
    try:
        with open(output_path, 'w', encoding='utf-8') as f:
            f.write("===== SEZNAM SOUBORŮ KÓDU =====\n\n")
            
            # Seřadíme soubory podle cesty
            sorted_files = sorted(files_data, key=lambda x: x["cesta"])
            
            # Rozdělíme podle jazyka
            files_by_language = {}
            for file in sorted_files:
                if file["jazyk"] not in files_by_language:
                    files_by_language[file["jazyk"]] = []
                files_by_language[file["jazyk"]].append(file)
            
            # Zapisujeme podle jazyků
            for language, lang_files in sorted(files_by_language.items()):
                f.write(f"\n--- {language} ({len(lang_files)} souborů) ---\n")
                for file in lang_files:
                    f.write(f"{file['cesta']}\n")
            
            # Zapíšeme informace o aktualizovaných souborech
            if updated_files:
                f.write("\n\n===== AKTUALIZOVANÉ SOUBORY =====\n\n")
                for file in updated_files:
                    f.write(f"{file['cesta']}\n")
            
            # Přidáme statistiky
            f.write("\n\n===== STATISTIKY =====\n\n")
            f.write(f"Celkový počet souborů: {len(files_data)}\n")
            f.write(f"Počet aktualizovaných souborů: {len(updated_files)}\n")
            # Oprava: Správně importujeme a používáme datetime
            import datetime
            f.write(f"Datum exportu: {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
            
            # Přidáme obsahy všech souborů kódu
            f.write("\n\n===== OBSAH SOUBORŮ KÓDU =====\n\n")
            for file in sorted_files:
                f.write(f"\n\n--- SOUBOR: {file['cesta']} ({file['jazyk']}) ---\n")
                f.write("```\n")
                f.write(file['obsah'])
                f.write("\n```\n")
            
        print(f"Vytvořen textový soubor {output_path} včetně obsahu kódů")
    except Exception as e:
        print(f"Chyba při zápisu do textového souboru: {e}")

def import_datetime():
    """Importuje knihovnu datetime."""
    import datetime
    return datetime

def create_index_file(file_chunks, output_dir="."):
    """Vytvoří indexový soubor obsahující seznam všech souborů a jejich obsahu."""
    # Oprava: Správně importujeme a používáme datetime
    import datetime
    index_data = {
        "metadata": {
            "celkem_souboru": len(file_chunks),
            "celkem_kodu": sum(len(chunk) for chunk in file_chunks),
            "verze": "1.0",
            "datum_exportu": datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        },
        "soubory": []
    }
    
    # Pro každý chunk vytvoříme záznam obsahující seznam souborů v něm
    for i, chunk in enumerate(file_chunks):
        chunk_filenames = [file["cesta"] for file in chunk]
        base_filename = get_sanitized_filename(chunk_filenames)
        output_filename = f"{base_filename}_cast{i+1}.json"
        
        file_info = []
        for file in chunk:
            file_info.append({
                "cesta": file["cesta"],
                "jazyk": file["jazyk"],
                "pripona": file["pripona"],
                "checksum": file["checksum"]
            })
        
        index_data["soubory"].append({
            "nazev_souboru": output_filename,
            "pocet_kodu": len(chunk),
            "obsazene_kody": file_info
        })
    
    # Zapíšeme index do souboru
    index_filename = os.path.join(output_dir, "kody_index.json")
    try:
        with open(index_filename, 'w', encoding='utf-8') as f:
            json.dump(index_data, f, ensure_ascii=False, indent=2)
        print(f"Vytvořen indexový soubor {index_filename}")
    except Exception as e:
        print(f"Chyba při zápisu do indexového souboru: {e}")

if __name__ == "__main__":
    # Získáme data o souborech z aktuálního adresáře
    data = collect_files(".")
    
    # Výstupní adresář pro soubory s kódy
    output_dir = "kody_export"
    
    # Vytvoříme výstupní soubory
    num_files = create_output_files(data, output_dir, create_txt=True)
    
    print(f"Dokončeno! Vytvořeno {num_files} JSON souborů v adresáři '{output_dir}'.")
    print(f"Vytvořen také soubor kody.txt obsahující všechny zdrojové kódy.")