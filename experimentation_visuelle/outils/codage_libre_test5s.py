# Aide au codage des réponses libres (Q0 « qu'est-ce que c'était », Q0b « tout ce dont vous vous souvenez, dans l'ordre »).
# Repère des mots-clés par catégorie et leur ORDRE d'apparition : ce qu'un testeur cite en premier est ce qui l'a le plus marqué.
# C'est une aide à la lecture, PAS une mesure : le codage final se fait à la main (le texte brut reste dans le rapport).
import re, unicodedata

CATEGORIES = {
    "statue ou roi": ["statue", "roi", "couronne", "dore", "colosse", "monument", "sculpture", "personnage", "souverain", "or "],
    "ville / habitations": ["ville", "village", "maison", "batiment", "cite", "quartier", "habitation", "immeuble", "bourg"],
    "nuit / brume / sombre": ["nuit", "brume", "brouillard", "sombre", "noir", "obscur", "nuage", "tenebre", "fumee", "noirceur"],
    "lumière / vie": ["lumiere", "eclaire", "allume", "lampe", "fenetre", "chaud", "lueur", "luminaire", "anime"],
    "cimetière / mort": ["cimetiere", "tombe", "mort", "necropole", "crypte", "squelette", "os "],
    "église / temple / château": ["eglise", "cathedrale", "temple", "chapelle", "chateau", "forteresse", "palais"],
    "jeu": ["jeu", "city builder", "simcity", "caesar", "strategie", "pixel", "jeu video"],
    "fantasy / irréel": ["fantasy", "fantastique", "magique", "onirique", "reve", "fantome", "ame"],
}

def normaliser(t):
    t = unicodedata.normalize("NFD", str(t).lower())
    return "".join(c for c in t if unicodedata.category(c) != "Mn") + " "

def coder(texte):
    """Renvoie {catégorie: position du premier mot-clé (en caractères)}, triée par ordre d'apparition."""
    n = normaliser(texte); trouve = {}
    for cat, mots in CATEGORIES.items():
        pos = [n.find(m) for m in mots if n.find(m) >= 0]
        if pos: trouve[cat] = min(pos)
    return dict(sorted(trouve.items(), key=lambda kv: kv[1]))

def ligne(texte):
    c = coder(texte)
    if not c: return "aucun mot-clé reconnu (lire à la main)"
    return " > ".join("%d. %s" % (i + 1, cat) for i, cat in enumerate(c))

def rang_statue(q0, q0b):
    """Rang d'apparition de « statue ou roi » dans Q0b (la question « dans l'ordre ») ; à défaut dans Q0.
    Renvoie (rang, source) : rang 1 = cité en premier ; (None, None) si jamais cité."""
    for source, texte in (("Q0b", q0b), ("Q0", q0)):
        ordre = list(coder(texte))
        if "statue ou roi" in ordre:
            return ordre.index("statue ou roi") + 1, source
    return None, None

if __name__ == "__main__":
    for t in ("Un roi, une ville et du brouillard", "Jeu city builder royaume des morts", "des maisons dans la nuit, une statue doree", "rien de special"):
        print("%-45s : %s" % (t, ligne(t)))
