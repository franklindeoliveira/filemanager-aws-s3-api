package br.com.franklin.aws.s3.filemanager;

import br.com.franklin.aws.s3.filemanager.S3Service;

import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.util.List;

@RestController
@RequestMapping("/s3")
public class S3Controller {

  private final S3Service s3Service;

  public S3Controller(S3Service s3Service) {
    this.s3Service = s3Service;
  }

  @PostMapping("/upload")
  public String upload(@RequestParam("file") MultipartFile file,
                       @RequestParam(value = "prefix", required = false) String prefix) throws Exception {
    s3Service.uploadFile(file, prefix);
    return "Upload concluido!";
  }

  @GetMapping("/list")
  public List<String> list(@RequestParam(value = "prefix", required = false) String prefix) {
    return s3Service.listFiles(prefix);
  }

  @GetMapping("/download")
  public String download(@RequestParam("key") String key) throws Exception {
    File file = s3Service.downloadFile(key);
    return "Arquivo baixado para: " + file.getAbsolutePath();
  }
}
