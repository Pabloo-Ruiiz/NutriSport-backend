package com.nutrisport.catalogo.servicio;

import com.nutrisport.comun.util.TextoNormalizado;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Traducción de los ingredientes de TheMealDB (en inglés) a los alimentos del catálogo (en castellano). Sin ella,
 * "Chicken Breast" no se parece a "Pechuga de pollo cruda" y, sin clave de USDA, el ingrediente quedaba sin
 * emparejar y la receta INCOMPLETO.
 * <p>
 * Se prueba el nombre tal cual, sin los descriptores de preparación ("chopped", "fresh", "large"…), en singular y,
 * por último, con sus dos y su última palabra ("red onions" → "red onion" → "onion"). Cada clave apunta al nombre
 * exacto de un alimento del catálogo; si ese alimento no existe, no se empareja (el resto del flujo sigue igual).
 * Las cantidades en crudo se emparejan con el alimento crudo, para que los gramos y los nutrientes cuadren.
 */
public final class TraduccionIngredientes {

    private TraduccionIngredientes() {
    }

    /** Palabras que describen la preparación o el tamaño y no cambian el alimento. */
    private static final Set<String> DESCRIPTORES = Set.of("chopped", "diced", "sliced", "minced", "fresh", "freshly",
            "large", "small", "medium", "finely", "roughly", "thinly", "grated", "crushed", "peeled", "boneless",
            "skinless", "trimmed", "halved", "quartered", "beaten", "softened", "melted", "organic", "free", "range",
            "ripe", "frozen", "dried", "whole", "raw", "plain", "pitted", "shredded", "cubed", "rinsed", "drained",
            "tinned", "canned", "can", "of", "and", "to", "serve", "for", "the", "a", "pieces", "piece", "fillets",
            "fillet", "extra", "lean", "unsalted", "salted", "cold", "warm", "hot", "boiled", "uncooked");

    /**
     * Ingredientes que no se deben traducir por su última palabra (la leche de coco no es leche): sin
     * equivalente en el catálogo, se dejan al resto del flujo.
     */
    private static final Set<String> NO_TRADUCIR = Set.of("coconut milk", "coconut cream", "rice milk",
            "condensed milk", "evaporated milk", "cream of tartar", "cream cheese",
            "peanut oil", "sesame oil", "fish sauce", "oyster sauce", "hoisin sauce", "egg roll wrappers");

    /** Inglés (normalizado) → nombre exacto del alimento en el catálogo. */
    static final Map<String, String> DICCIONARIO = Map.ofEntries(
            // Aves
            Map.entry("chicken", "Pechuga de pollo cruda"),
            Map.entry("chicken breast", "Pechuga de pollo cruda"),
            Map.entry("chicken breasts", "Pechuga de pollo cruda"),
            Map.entry("chicken thigh", "Muslo de pollo asado sin piel"),
            Map.entry("chicken thighs", "Muslo de pollo asado sin piel"),
            Map.entry("chicken legs", "Muslo de pollo asado sin piel"),
            Map.entry("chicken drumsticks", "Muslo de pollo asado sin piel"),
            Map.entry("turkey", "Pechuga de pavo a la plancha"),
            Map.entry("turkey breast", "Pechuga de pavo a la plancha"),
            Map.entry("chicken stock", "Caldo de pollo envasado"),
            Map.entry("chicken broth", "Caldo de pollo envasado"),
            // Carnes
            Map.entry("beef", "Filete de ternera crudo"),
            Map.entry("steak", "Filete de ternera crudo"),
            Map.entry("beef steak", "Filete de ternera crudo"),
            Map.entry("sirloin steak", "Filete de ternera crudo"),
            Map.entry("stewing beef", "Filete de ternera crudo"),
            Map.entry("beef brisket", "Filete de ternera crudo"),
            Map.entry("minced beef", "Carne picada de ternera cruda"),
            Map.entry("ground beef", "Carne picada de ternera cruda"),
            Map.entry("beef mince", "Carne picada de ternera cruda"),
            Map.entry("mince", "Carne picada de ternera cruda"),
            Map.entry("beef stock", "Caldo de pollo envasado"),
            Map.entry("pork", "Lomo de cerdo a la plancha"),
            Map.entry("pork loin", "Lomo de cerdo a la plancha"),
            Map.entry("pork chops", "Lomo de cerdo a la plancha"),
            Map.entry("pork chop", "Lomo de cerdo a la plancha"),
            Map.entry("pork tenderloin", "Solomillo de cerdo asado"),
            Map.entry("pork ribs", "Costillas de cerdo asadas"),
            Map.entry("ribs", "Costillas de cerdo asadas"),
            Map.entry("sausages", "Salchichas frescas de cerdo"),
            Map.entry("sausage", "Salchichas frescas de cerdo"),
            Map.entry("chorizo", "Chorizo"),
            Map.entry("ham", "Jamón cocido"),
            Map.entry("prosciutto", "Jamón serrano"),
            Map.entry("parma ham", "Jamón serrano"),
            Map.entry("lamb", "Chuletas de cordero a la plancha"),
            Map.entry("lamb chops", "Chuletas de cordero a la plancha"),
            Map.entry("lamb mince", "Chuletas de cordero a la plancha"),
            Map.entry("rabbit", "Conejo a la plancha"),
            Map.entry("liver", "Hígado de ternera a la plancha"),
            // Pescados y mariscos
            Map.entry("salmon", "Salmón crudo"),
            Map.entry("smoked salmon", "Salmón ahumado"),
            Map.entry("cod", "Bacalao fresco al horno"),
            Map.entry("white fish", "Bacalao fresco al horno"),
            Map.entry("salt cod", "Bacalao desalado"),
            Map.entry("hake", "Merluza cruda"),
            Map.entry("tuna", "Atún en conserva al natural"),
            Map.entry("tuna steak", "Atún fresco a la plancha"),
            Map.entry("sardines", "Sardinas en aceite"),
            Map.entry("mackerel", "Caballa a la plancha"),
            Map.entry("sea bass", "Lubina al horno"),
            Map.entry("sea bream", "Dorada al horno"),
            Map.entry("monkfish", "Rape a la plancha"),
            Map.entry("sole", "Lenguado a la plancha"),
            Map.entry("trout", "Trucha a la plancha"),
            Map.entry("prawns", "Langostinos cocidos"),
            Map.entry("king prawns", "Langostinos cocidos"),
            Map.entry("tiger prawns", "Langostinos cocidos"),
            Map.entry("shrimp", "Langostinos cocidos"),
            Map.entry("mussels", "Mejillones cocidos"),
            Map.entry("clams", "Almejas al vapor"),
            Map.entry("squid", "Calamares a la plancha"),
            Map.entry("octopus", "Pulpo cocido"),
            // Huevos
            Map.entry("egg", "Huevo crudo"),
            Map.entry("eggs", "Huevo crudo"),
            Map.entry("egg white", "Clara de huevo"),
            Map.entry("egg whites", "Clara de huevo"),
            Map.entry("egg yolk", "Yema de huevo"),
            Map.entry("egg yolks", "Yema de huevo"),
            // Lácteos
            Map.entry("milk", "Leche entera"),
            Map.entry("whole milk", "Leche entera"),
            Map.entry("semi skimmed milk", "Leche semidesnatada"),
            Map.entry("skimmed milk", "Leche desnatada"),
            Map.entry("soy milk", "Bebida de soja sin azúcar"),
            Map.entry("soya milk", "Bebida de soja sin azúcar"),
            Map.entry("almond milk", "Bebida de almendra sin azúcar"),
            Map.entry("oat milk", "Bebida de avena"),
            Map.entry("yogurt", "Yogur natural"),
            Map.entry("yoghurt", "Yogur natural"),
            Map.entry("natural yoghurt", "Yogur natural"),
            Map.entry("greek yogurt", "Yogur griego"),
            Map.entry("greek yoghurt", "Yogur griego"),
            Map.entry("cream", "Nata para cocinar"),
            Map.entry("double cream", "Nata para cocinar"),
            Map.entry("single cream", "Nata para cocinar"),
            Map.entry("heavy cream", "Nata para cocinar"),
            Map.entry("whipping cream", "Nata para cocinar"),
            Map.entry("butter", "Mantequilla"),
            Map.entry("parmesan", "Queso parmesano"),
            Map.entry("parmesan cheese", "Queso parmesano"),
            Map.entry("parmigiano reggiano", "Queso parmesano"),
            Map.entry("mozzarella", "Queso mozzarella"),
            Map.entry("mozzarella cheese", "Queso mozzarella"),
            Map.entry("cheddar cheese", "Queso semicurado"),
            Map.entry("cheddar", "Queso semicurado"),
            Map.entry("cheese", "Queso semicurado"),
            Map.entry("goats cheese", "Rulo de queso de cabra"),
            Map.entry("ricotta", "Requesón"),
            Map.entry("cottage cheese", "Queso cottage"),
            Map.entry("feta", "Queso fresco de Burgos"),
            Map.entry("feta cheese", "Queso fresco de Burgos"),
            // Verduras y hortalizas
            Map.entry("onion", "Cebolla"),
            Map.entry("onions", "Cebolla"),
            Map.entry("red onion", "Cebolla"),
            Map.entry("white onion", "Cebolla"),
            Map.entry("brown onion", "Cebolla"),
            Map.entry("shallots", "Cebolla"),
            Map.entry("shallot", "Cebolla"),
            Map.entry("spring onions", "Cebolla"),
            Map.entry("garlic", "Ajo"),
            Map.entry("garlic clove", "Ajo"),
            Map.entry("garlic cloves", "Ajo"),
            Map.entry("tomato", "Tomate"),
            Map.entry("tomatoes", "Tomate"),
            Map.entry("cherry tomatoes", "Tomate"),
            Map.entry("plum tomatoes", "Tomate"),
            Map.entry("chopped tomatoes", "Tomate triturado en conserva"),
            Map.entry("passata", "Tomate triturado en conserva"),
            Map.entry("tomato sauce", "Tomate frito"),
            Map.entry("carrot", "Zanahoria cruda"),
            Map.entry("carrots", "Zanahoria cruda"),
            Map.entry("potato", "Patata cruda"),
            Map.entry("potatoes", "Patata cruda"),
            Map.entry("sweet potato", "Boniato cocido"),
            Map.entry("sweet potatoes", "Boniato cocido"),
            Map.entry("red pepper", "Pimiento rojo"),
            Map.entry("red bell pepper", "Pimiento rojo"),
            Map.entry("bell pepper", "Pimiento rojo"),
            Map.entry("peppers", "Pimiento rojo"),
            Map.entry("green pepper", "Pimiento verde"),
            Map.entry("courgette", "Calabacín crudo"),
            Map.entry("courgettes", "Calabacín crudo"),
            Map.entry("zucchini", "Calabacín crudo"),
            Map.entry("aubergine", "Berenjena"),
            Map.entry("eggplant", "Berenjena"),
            Map.entry("cucumber", "Pepino"),
            Map.entry("mushrooms", "Champiñones crudos"),
            Map.entry("mushroom", "Champiñones crudos"),
            Map.entry("green beans", "Judías verdes cocidas"),
            Map.entry("broccoli", "Brócoli crudo"),
            Map.entry("spinach", "Espinacas crudas"),
            Map.entry("lettuce", "Lechuga"),
            Map.entry("celery", "Apio"),
            Map.entry("leek", "Puerro"),
            Map.entry("leeks", "Puerro"),
            Map.entry("cauliflower", "Coliflor cocida"),
            Map.entry("pumpkin", "Calabaza asada"),
            Map.entry("butternut squash", "Calabaza asada"),
            Map.entry("sweetcorn", "Maíz dulce en conserva"),
            Map.entry("corn", "Maíz dulce en conserva"),
            Map.entry("peas", "Guisantes cocidos"),
            Map.entry("asparagus", "Espárragos verdes a la plancha"),
            Map.entry("beetroot", "Remolacha cocida"),
            Map.entry("rocket", "Rúcula"),
            Map.entry("arugula", "Rúcula"),
            Map.entry("cabbage", "Repollo cocido"),
            Map.entry("artichoke", "Alcachofa cocida"),
            Map.entry("olives", "Aceitunas verdes"),
            Map.entry("black olives", "Aceitunas verdes"),
            Map.entry("green olives", "Aceitunas verdes"),
            Map.entry("avocado", "Aguacate"),
            // Frutas
            Map.entry("lemon", "Limón"),
            Map.entry("lemons", "Limón"),
            Map.entry("lemon juice", "Limón"),
            Map.entry("lime", "Limón"),
            Map.entry("lime juice", "Limón"),
            Map.entry("orange", "Naranja"),
            Map.entry("orange juice", "Zumo de naranja natural"),
            Map.entry("apple", "Manzana"),
            Map.entry("apples", "Manzana"),
            Map.entry("banana", "Plátano"),
            Map.entry("bananas", "Plátano"),
            Map.entry("strawberries", "Fresas"),
            Map.entry("blueberries", "Arándanos"),
            Map.entry("raspberries", "Frambuesas"),
            Map.entry("mango", "Mango"),
            Map.entry("pineapple", "Piña"),
            Map.entry("raisins", "Pasas"),
            Map.entry("sultanas", "Pasas"),
            Map.entry("dates", "Dátiles secos"),
            Map.entry("desiccated coconut", "Coco rallado"),
            Map.entry("coconut", "Coco rallado"),
            Map.entry("peach", "Melocotón"),
            Map.entry("pear", "Pera"),
            Map.entry("grapes", "Uvas"),
            Map.entry("cherries", "Cerezas"),
            Map.entry("figs", "Higos"),
            Map.entry("pomegranate", "Granada"),
            Map.entry("dried apricots", "Orejones de albaricoque"),
            // Cereales, pan y pasta (en crudo)
            Map.entry("rice", "Arroz blanco crudo"),
            Map.entry("white rice", "Arroz blanco crudo"),
            Map.entry("long grain rice", "Arroz blanco crudo"),
            Map.entry("basmati rice", "Arroz blanco crudo"),
            Map.entry("jasmine rice", "Arroz blanco crudo"),
            Map.entry("arborio rice", "Arroz blanco crudo"),
            Map.entry("risotto rice", "Arroz blanco crudo"),
            Map.entry("paella rice", "Arroz blanco crudo"),
            Map.entry("brown rice", "Arroz integral crudo"),
            Map.entry("pasta", "Pasta cruda"),
            Map.entry("spaghetti", "Pasta cruda"),
            Map.entry("penne", "Pasta cruda"),
            Map.entry("penne rigate", "Pasta cruda"),
            Map.entry("linguine", "Pasta cruda"),
            Map.entry("fettuccine", "Pasta cruda"),
            Map.entry("tagliatelle", "Pasta cruda"),
            Map.entry("macaroni", "Pasta cruda"),
            Map.entry("lasagne sheets", "Pasta cruda"),
            Map.entry("noodles", "Pasta cruda"),
            Map.entry("egg noodles", "Pasta cruda"),
            Map.entry("rice noodles", "Pasta cruda"),
            Map.entry("flour", "Harina de trigo"),
            Map.entry("plain flour", "Harina de trigo"),
            Map.entry("all purpose flour", "Harina de trigo"),
            Map.entry("self raising flour", "Harina de trigo"),
            Map.entry("oats", "Copos de avena"),
            Map.entry("rolled oats", "Copos de avena"),
            Map.entry("porridge oats", "Copos de avena"),
            Map.entry("quinoa", "Quinoa cruda"),
            Map.entry("bread", "Pan blanco de barra"),
            Map.entry("white bread", "Pan blanco de barra"),
            Map.entry("baguette", "Pan blanco de barra"),
            Map.entry("breadcrumbs", "Pan rallado"),
            Map.entry("tortillas", "Tortilla de trigo"),
            Map.entry("flour tortillas", "Tortilla de trigo"),
            Map.entry("pitta bread", "Pan de pita"),
            Map.entry("pita bread", "Pan de pita"),
            // Legumbres y proteína vegetal
            Map.entry("chickpeas", "Garbanzos cocidos en conserva"),
            Map.entry("lentils", "Lentejas crudas"),
            Map.entry("red lentils", "Lentejas crudas"),
            Map.entry("green lentils", "Lentejas crudas"),
            Map.entry("kidney beans", "Alubias rojas cocidas"),
            Map.entry("cannellini beans", "Alubias blancas en conserva"),
            Map.entry("butter beans", "Alubias blancas en conserva"),
            Map.entry("white beans", "Alubias blancas en conserva"),
            Map.entry("tofu", "Tofu firme"),
            Map.entry("edamame", "Edamame cocido"),
            // Frutos secos y semillas
            Map.entry("almonds", "Almendras crudas"),
            Map.entry("walnuts", "Nueces"),
            Map.entry("hazelnuts", "Avellanas"),
            Map.entry("cashew nuts", "Anacardos"),
            Map.entry("cashews", "Anacardos"),
            Map.entry("pistachios", "Pistachos tostados"),
            Map.entry("peanuts", "Cacahuetes tostados"),
            Map.entry("peanut butter", "Crema de cacahuete"),
            Map.entry("sesame seeds", "Semillas de sésamo"),
            Map.entry("chia seeds", "Semillas de chía"),
            Map.entry("sunflower seeds", "Pipas de girasol peladas"),
            // Grasas
            Map.entry("olive oil", "Aceite de oliva"),
            Map.entry("extra virgin olive oil", "Aceite de oliva virgen extra"),
            Map.entry("vegetable oil", "Aceite de girasol"),
            Map.entry("sunflower oil", "Aceite de girasol"),
            Map.entry("oil", "Aceite de girasol"),
            Map.entry("coconut oil", "Aceite de coco"),
            Map.entry("mayonnaise", "Mayonesa"),
            // Añadidos tras simular el catálogo de TheMealDB (los más frecuentes sin traducir)
            Map.entry("tomato puree", "Tomate frito"),
            Map.entry("tomato paste", "Tomate frito"),
            Map.entry("scallions", "Cebolla"),
            Map.entry("scallion", "Cebolla"),
            Map.entry("yellow pepper", "Pimiento rojo"),
            Map.entry("egg plants", "Berenjena"),
            Map.entry("sesame seed", "Semillas de sésamo"),
            Map.entry("cornstarch", "Harina de trigo"),
            Map.entry("cornflour", "Harina de trigo"),
            Map.entry("corn flour", "Harina de trigo"),
            Map.entry("bread flour", "Harina de trigo"),
            Map.entry("strong white bread flour", "Harina de trigo"),
            Map.entry("chicken breast fillets", "Pechuga de pollo cruda"),
            Map.entry("minced pork", "Lomo de cerdo a la plancha"),
            Map.entry("pork shoulder", "Lomo de cerdo a la plancha"),
            Map.entry("lamb leg", "Chuletas de cordero a la plancha"),
            Map.entry("lamb shoulder", "Chuletas de cordero a la plancha"),
            Map.entry("beef fillet", "Filete de ternera crudo"),
            Map.entry("braising steak", "Filete de ternera crudo"),
            Map.entry("chuck steak", "Filete de ternera crudo"),
            Map.entry("salmon fillets", "Salmón crudo"),
            Map.entry("cod fillets", "Bacalao fresco al horno"),
            Map.entry("haddock", "Bacalao fresco al horno"),
            Map.entry("white fish fillets", "Bacalao fresco al horno"),
            Map.entry("raw king prawns", "Langostinos cocidos"),
            Map.entry("cheddar cheese grated", "Queso semicurado"),
            Map.entry("parmesan cheese grated", "Queso parmesano"),
            Map.entry("milk chocolate", "Chocolate negro 70 %"),
            Map.entry("chocolate", "Chocolate negro 70 %"),
            Map.entry("muscovado sugar", "Azúcar blanco"),
            Map.entry("dark brown sugar", "Azúcar blanco"),
            Map.entry("light brown sugar", "Azúcar blanco"),
            Map.entry("golden syrup", "Miel"),
            Map.entry("maple syrup", "Miel"),
            Map.entry("red onions", "Cebolla"),
            Map.entry("potatoe", "Patata cruda"),
            Map.entry("new potatoes", "Patata cruda"),
            Map.entry("baby potatoes", "Patata cruda"),
            Map.entry("floury potatoes", "Patata cruda"),
            Map.entry("vine tomatoes", "Tomate"),
            Map.entry("baby spinach", "Espinacas crudas"),
            Map.entry("frozen peas", "Guisantes congelados"),
            Map.entry("sour cream", "Nata para cocinar"),
            Map.entry("creme fraiche", "Nata para cocinar"),
            // Despensa
            Map.entry("sugar", "Azúcar blanco"),
            Map.entry("caster sugar", "Azúcar blanco"),
            Map.entry("granulated sugar", "Azúcar blanco"),
            Map.entry("brown sugar", "Azúcar blanco"),
            Map.entry("icing sugar", "Azúcar blanco"),
            Map.entry("honey", "Miel"),
            Map.entry("salt", "Sal"),
            Map.entry("sea salt", "Sal"),
            Map.entry("soy sauce", "Salsa de soja"),
            Map.entry("vinegar", "Vinagre de vino"),
            Map.entry("white wine vinegar", "Vinagre de vino"),
            Map.entry("red wine vinegar", "Vinagre de vino"),
            Map.entry("mustard", "Mostaza"),
            Map.entry("dijon mustard", "Mostaza"),
            Map.entry("ketchup", "Kétchup"),
            Map.entry("dark chocolate", "Chocolate negro 70 %"),
            Map.entry("cocoa", "Cacao puro en polvo"),
            Map.entry("cocoa powder", "Cacao puro en polvo"),
            Map.entry("water", "Agua mineral"),
            Map.entry("vegetable stock", "Caldo de verduras envasado"),
            Map.entry("stock", "Caldo de verduras envasado"),
            Map.entry("jam", "Mermelada"),
            Map.entry("ice cream", "Helado de vainilla"),
            Map.entry("coffee", "Café solo"));

    /**
     * Nombres del catálogo a probar para un ingrediente en inglés, del más al menos específico (sin repetir).
     * Vacío si no hay ninguno en el diccionario.
     */
    public static List<String> traducir(String nombreOriginal) {
        if (nombreOriginal == null) {
            return List.of();
        }
        String base = TextoNormalizado.normalizar(nombreOriginal).replaceAll("[^a-z ]", " ")
                .replaceAll("\\s+", " ").strip();
        if (base.isEmpty()) {
            return List.of();
        }
        List<String> palabras = new ArrayList<>(List.of(base.split(" ")));
        List<String> utiles = palabras.stream().filter(p -> !DESCRIPTORES.contains(p)).toList();
        String limpio = String.join(" ", utiles);
        if (NO_TRADUCIR.contains(base) || NO_TRADUCIR.contains(limpio)) {
            return List.of();
        }

        Set<String> claves = new LinkedHashSet<>();
        claves.add(base);
        claves.add(limpio);
        claves.add(singular(limpio));
        if (utiles.size() > 2) {
            String dos = String.join(" ", utiles.subList(utiles.size() - 2, utiles.size()));
            claves.add(dos);
            claves.add(singular(dos));
        }
        if (!utiles.isEmpty()) {
            String ultima = utiles.get(utiles.size() - 1);
            claves.add(ultima);
            claves.add(singular(ultima));
        }
        Set<String> nombres = new LinkedHashSet<>();
        for (String clave : claves) {
            String nombre = DICCIONARIO.get(clave);
            if (nombre != null) {
                nombres.add(nombre);
            }
        }
        return List.copyOf(nombres);
    }

    /** Singular sencillo del inglés ("tomatoes" → "tomato", "onions" → "onion"), palabra a palabra. */
    static String singular(String texto) {
        List<String> resultado = new ArrayList<>();
        for (String palabra : texto.split(" ")) {
            if (palabra.endsWith("oes") && palabra.length() > 4) {
                resultado.add(palabra.substring(0, palabra.length() - 2));
            } else if (palabra.endsWith("s") && !palabra.endsWith("ss") && palabra.length() > 3) {
                resultado.add(palabra.substring(0, palabra.length() - 1));
            } else {
                resultado.add(palabra);
            }
        }
        return String.join(" ", resultado);
    }
}
