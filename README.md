```Windows CMD shell | Platform: Win 10 / 11 / Server 2025```

# Windows waste-cleaning three-headed monster CMD script.
Copy trechend.cmd to
%SystemRoot%\System32\GroupPolicy\Machine\Scripts\Shutdown\
and install it with the shutdown policy.

![Install](https://github.com/CloudProcessing/EllenTrechend/blob/2a00589fff36bfbf8a3eea659a8a29b5b7d1acd8/img/261130030526.jpg)

The script is launching three separate processes to clean up windows garbage. Like the fairy tale creature's heads, providing uneven performance. The main process acts like as a sentinel waiting for jobs to finish, aggregates the results and puts the corresponding event into the application event log.

With verbose parameter the user folder cleaning process acts little longer wiping out files before folders.

### 📄 License
This project is licensed under the **Apache License 2.0** - see the [LICENSE](LICENSE) file for the full text.

*SPDX-License-Identifier: Apache-2.0*
