import java.io.*;
import java.net.MalformedURLException;
import java.net.URL;
import java.nio.channels.Channels;
import java.nio.channels.ReadableByteChannel;
public class Main {
    private static final String IN_FILE_TXT = "in.txt";
    private static final String PATH_TO_IMAGES = "images";
    public static void main(String[] args) {
        File imagesDir = new File(PATH_TO_IMAGES);
        if (!imagesDir.exists()) {
            if (imagesDir.mkdirs()) {
                System.out.println("Создана директория для изображений: " + PATH_TO_IMAGES);
            } else {
                System.err.println("Ошибка: Не удалось создать директорию для изображений: " + PATH_TO_IMAGES);
                return;
            }
        }
        BufferedReader imageUrlReader = null;
        int count = 0;
        try {
            System.out.println("Начинаем скачивание изображений из файла: " + IN_FILE_TXT + "...");
            imageUrlReader = new BufferedReader(new FileReader(IN_FILE_TXT));
            String imageUrlString;
            while ((imageUrlString = imageUrlReader.readLine()) != null) {
                imageUrlString = imageUrlString.trim();
                if (imageUrlString.isEmpty()) {
                    continue;
                }
                count++;
                String fileName = null;
                try {
                    URL url = new URL(imageUrlString);
                    String path = url.getPath();
                    fileName = path.substring(path.lastIndexOf('/') + 1);
                    if (fileName.contains("?")) {
                        fileName = fileName.split("\\?")[0];
                    }
                    if (fileName.isEmpty() || !fileName.contains(".")) {
                        String extension = getExtensionFromUrlPath(url);
                        if (extension == null) {
                            extension = "jpg";
                        }
                        fileName = "image_" + count + "." + extension;
                    }
                } catch (MalformedURLException e) {
                    System.err.println("Ошибка в URL-адресе (пропускаем): " + imageUrlString + " - " + e.getMessage());
                    fileName = "image_" + count + ".jpg";
                    continue;
                }
                String fullPathFileName = PATH_TO_IMAGES + File.separator + fileName;
                System.out.print("Скачиваю: " + imageUrlString + " -> " + fullPathFileName + "... ");
                downloadUsingNIO(imageUrlString, fullPathFileName);
                System.out.println("Скачано успешно!");
            }
        } catch (IOException e) {
            System.err.println("Ошибка при чтении файла или скачивании: " + e.getMessage());
            e.printStackTrace();
        } finally {
            if (imageUrlReader != null) {
                try {
                    imageUrlReader.close();
                } catch (IOException e) {
                    System.err.println("Ошибка при закрытии файла " + IN_FILE_TXT + ": " + e.getMessage());
                }
            }
        }
        System.out.println("Скачивание изображений завершено. Всего скачано: " + count + " изображений.");
    }
    private static String getExtensionFromUrlPath(URL url) {
        String path = url.getPath();
        int dotIndex = path.lastIndexOf('.');
        if (dotIndex > 0 && dotIndex < path.length() - 1) {
            String ext = path.substring(dotIndex + 1).split("\\?")[0];
            if (ext.equalsIgnoreCase("jpeg")) return "jpg";
            if (ext.equalsIgnoreCase("png") || ext.equalsIgnoreCase("gif") ||
                    ext.equalsIgnoreCase("bmp") || ext.equalsIgnoreCase("webp") ||
                    ext.equalsIgnoreCase("svg")) return ext.toLowerCase();
            return ext.toLowerCase();
        }
        return null;
    }
    private static void downloadUsingNIO(String urlStr, String fileFullPath) throws IOException {
        URL url = new URL(urlStr);
        ReadableByteChannel rbc = null;
        FileOutputStream fos = null;
        try {
            rbc = Channels.newChannel(url.openStream());
            fos = new FileOutputStream(fileFullPath);
            fos.getChannel().transferFrom(rbc, 0, Long.MAX_VALUE);
        } finally {
            if (rbc != null) {
                try {
                    rbc.close();
                } catch (IOException e) {
                    System.err.println("Ошибка при закрытии ReadableByteChannel: " + e.getMessage());
                }
            }
            if (fos != null) {
                try {
                    fos.close();
                } catch (IOException e) {
                    System.err.println("Ошибка при закрытии FileOutputStream: " + e.getMessage());
                }
            }
        }
    }
}
