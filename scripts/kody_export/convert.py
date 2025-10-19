import os
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import letter
from reportlab.lib.units import inch

def txt_to_pdf(input_txt_path):
    # Získání absolutní cesty ke vstupnímu souboru
    input_txt_path = os.path.abspath(input_txt_path)
    
    # Zjištění složky, ve které se script nachází
    script_dir = os.path.dirname(os.path.abspath(__file__))
    
    # Vytvoření výstupní cesty PDF se stejným názvem jako txt soubor
    output_pdf_path = os.path.join(script_dir, os.path.splitext(os.path.basename(input_txt_path))[0] + '.pdf')
    
    # Otevření vstupního textového souboru
    try:
        with open(input_txt_path, 'r', encoding='utf-8') as file:
            text = file.read()
    except FileNotFoundError:
        print(f"Chyba: Soubor {input_txt_path} nebyl nalezen.")
        return
    except Exception as e:
        print(f"Nastala chyba při čtení souboru: {e}")
        return
    
    # Vytvoření PDF dokumentu
    c = canvas.Canvas(output_pdf_path, pagesize=letter)
    width, height = letter
    
    # Nastavení fontu a velikosti
    c.setFont("Helvetica", 12)
    
    # Okraje
    margin = inch
    
    # Proměnné pro umístění textu
    y = height - margin
    line_height = 14
    
    # Rozdělení textu na řádky
    lines = text.split('\n')
    
    # Zápis textu do PDF
    for line in lines:
        # Pokud není místo pro další řádek, přidej novou stránku
        if y < margin:
            c.showPage()
            c.setFont("Helvetica", 12)
            y = height - margin
        
        # Vypiš řádek
        c.drawString(margin, y, line)
        y -= line_height
    
    # Uložení PDF
    c.save()
    print(f"PDF soubor byl vytvořen: {output_pdf_path}")

# Příklad použití
def main():
    # Projdi všechny .txt soubory ve složce
    script_dir = os.path.dirname(os.path.abspath(__file__))
    
    # Najdi první .txt soubor ve složce
    txt_files = [f for f in os.listdir(script_dir) if f.endswith('.txt')]
    
    if not txt_files:
        print("Ve složce nebyl nalezen žádný .txt soubor.")
        return
    
    # Převeď první nalezený .txt soubor
    input_file = os.path.join(script_dir, txt_files[0])
    txt_to_pdf(input_file)

if __name__ == '__main__':
    main()
