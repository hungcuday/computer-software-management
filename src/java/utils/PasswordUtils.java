package utils;

import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/**
 * PasswordUtils - PBKDF2 with HmacSHA256
 * Format lưu chuỗi: iterations:saltBase64:hashBase64
 */
public final class PasswordUtils {
    private static final String ALGORITHM = "PBKDF2WithHmacSHA256";
    private static final int SALT_LEN = 16;            // bytes
    private static final int HASH_LEN = 32;            // bytes (256-bit)
    private static final int ITERATIONS = 100_000;     // đủ lớn để an toàn

    private PasswordUtils() {}

    public static String hash(String password) {
        if (password == null) throw new IllegalArgumentException("password == null");
        byte[] salt = new byte[SALT_LEN];
        SecureRandom sr = new SecureRandom();
        sr.nextBytes(salt);
        byte[] hash = pbkdf2(password.toCharArray(), salt, ITERATIONS, HASH_LEN);
        String sSalt = Base64.getEncoder().encodeToString(salt);
        String sHash = Base64.getEncoder().encodeToString(hash);
        return ITERATIONS + ":" + sSalt + ":" + sHash;
    }

    public static boolean verify(String password, String stored) {
        if (password == null || stored == null) return false;
        String[] parts = stored.split(":");
        if (parts.length != 3) return false;
        int iter;
        try {
            iter = Integer.parseInt(parts[0]);
        } catch (NumberFormatException e) {
            return false;
        }
        byte[] salt = Base64.getDecoder().decode(parts[1]);
        byte[] hash = Base64.getDecoder().decode(parts[2]);
        byte[] testHash = pbkdf2(password.toCharArray(), salt, iter, hash.length);
        return slowEquals(hash, testHash);
    }

    private static byte[] pbkdf2(char[] password, byte[] salt, int iterations, int bytes) {
        try {
            PBEKeySpec spec = new PBEKeySpec(password, salt, iterations, bytes * 8);
            SecretKeyFactory skf = SecretKeyFactory.getInstance(ALGORITHM);
            return skf.generateSecret(spec).getEncoded();
        } catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
            throw new IllegalStateException("Error while hashing a password: " + e.getMessage(), e);
        }
    }

    // So sánh kiểu constant-time để chống timing attack
    private static boolean slowEquals(byte[] a, byte[] b) {
        if (a.length != b.length) return false;
        int diff = 0;
        for (int i = 0; i < a.length; i++) diff |= a[i] ^ b[i];
        return diff == 0;
    }
}
    