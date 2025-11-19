package br.com.franklin.aws.s3.filemanager;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import software.amazon.awssdk.auth.credentials.AwsBasicCredentials;
import software.amazon.awssdk.auth.credentials.StaticCredentialsProvider;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.*;

import java.io.*;
import java.nio.file.Files;
import java.util.List;

@Service
public class S3Service {

  private final S3Client s3;
  private final String bucketName;

  public S3Service(
          @Value("${aws.region}") String region,
          @Value("${aws.s3.bucket}") String bucketName,
          @Value("${aws.s3.accessKey}") String accessKey,
          @Value("${aws.s3.secretKey}") String secretKey
  ) {
    this.bucketName = bucketName;
    this.s3 = S3Client.builder()
            .region(Region.of(region))
            .credentialsProvider(
                    StaticCredentialsProvider.create(AwsBasicCredentials.create(accessKey, secretKey))
            )
            .build();
  }

  public void uploadFile(MultipartFile file, String prefix) throws IOException {
    String key = (prefix != null && !prefix.isEmpty())
            ? prefix + "/" + file.getOriginalFilename()
            : file.getOriginalFilename();

    // Cria arquivo temporario
    File tempFile = Files.createTempFile("upload-", file.getOriginalFilename()).toFile();
    file.transferTo(tempFile);

    s3.putObject(
            PutObjectRequest.builder()
                    .bucket(bucketName)
                    .key(key)
                    .build(),
            tempFile.toPath()
    );

    tempFile.delete();
    System.out.println("Upload concluido: " + key);
  }

  public List<String> listFiles(String prefix) {
    ListObjectsV2Request.Builder req = ListObjectsV2Request.builder().bucket(bucketName);
    if (prefix != null && !prefix.isEmpty()) req.prefix(prefix);

    ListObjectsV2Response result = s3.listObjectsV2(req.build());
    result.contents().forEach(obj ->
            System.out.println("- " + obj.key() + " (" + obj.size() + " bytes)")
    );
    return result.contents().stream().map(S3Object::key).toList();
  }

  public File downloadFile(String key) throws IOException {
    String localPath = System.getProperty("java.io.tmpdir") + "/" + key.replace("/", "_");
    File localFile = new File(localPath);

    s3.getObject(
            GetObjectRequest.builder()
                    .bucket(bucketName)
                    .key(key)
                    .build(),
            localFile.toPath()
    );

    System.out.println("Arquivo baixado: " + localFile.getAbsolutePath());
    return localFile;
  }
}
