import java.io.FileReader;
import java.io.IOException;
import java.io.Reader;

public class Main {
    public static void main(String[] args) {
        if (args.length != 1) {
            System.err.println("Uso: java Main <arquivo_entrada.txt>");
            return;
        }

        try (Reader reader = new FileReader(args[0])) {
            Scanner scanner = new Scanner(reader);
            scanner.scanAll();
        } catch (IOException e) {
            System.err.println("Erro ao ler o arquivo: " + e.getMessage());
        }
    }
}
