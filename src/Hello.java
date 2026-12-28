// Sanitized application reference based on the recorded Java 21 lab behavior.
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpExchange;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.io.IOException;

public class Hello {
    private static final String MESSAGE = "GitLab Jenkins CI/CD successful!";

    public static void main(String[] args) throws IOException {
        if (args.length == 0) {
            System.out.println(MESSAGE);
            return;
        }
        if (args.length != 1 || !"--serve".equals(args[0])) {
            throw new IllegalArgumentException("Unknown argument");
        }
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 8081), 0);
        server.createContext("/", e -> respond(e, MESSAGE));
        server.createContext("/health", e -> respond(e, "OK"));
        server.createContext("/version", e -> respond(e, "1.1.0"));
        server.start();
        System.out.println("Java application listening locally");
    }

    private static void respond(HttpExchange exchange, String message) throws IOException {
        byte[] response = message.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", "text/plain; charset=UTF-8");
        exchange.sendResponseHeaders(200, response.length);
        try (var output = exchange.getResponseBody()) {
            output.write(response);
        }
    }
}
