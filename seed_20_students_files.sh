#!/usr/bin/env bash
# Puts small sample files in the uploads folder for the documents in seed_20_students.sql,
# so "View" and "Download" open something. Run it in WSL (Ubuntu), from this folder
# (the sed drops Windows line endings, in case Git added them):
#     sed 's/\r$//' seed_20_students_files.sh | bash
# It only adds new files; it never changes or deletes existing ones.
set -eu
DIR=/var/www/wmsu_uploads
sudo mkdir -p "$DIR"
PDF='JVBERi0xLjQKMSAwIG9iago8PCAvVHlwZSAvQ2F0YWxvZyAvUGFnZXMgMiAwIFIgPj4KZW5kb2JqCjIgMCBvYmoKPDwgL1R5cGUgL1BhZ2VzIC9LaWRzIFszIDAgUl0gL0NvdW50IDEgPj4KZW5kb2JqCjMgMCBvYmoKPDwgL1R5cGUgL1BhZ2UgL1BhcmVudCAyIDAgUiAvTWVkaWFCb3ggWzAgMCA2MTIgNzkyXSAvQ29udGVudHMgNCAwIFIgL1Jlc291cmNlcyA8PCAvRm9udCA8PCAvRjEgNSAwIFIgPj4gPj4gPj4KZW5kb2JqCjQgMCBvYmoKPDwgL0xlbmd0aCAxMDMgPj4Kc3RyZWFtCkJUIC9GMSAxOCBUZiA2MCA3MjAgVGQgKFdNU1Ugc2FtcGxlIGRvY3VtZW50KSBUaiAwIC0zMCBUZCAvRjEgMTIgVGYgKFNlZWQgZGF0YSBmb3IgdGVzdGluZyBvbmx5LikgVGogRVQKZW5kc3RyZWFtCmVuZG9iago1IDAgb2JqCjw8IC9UeXBlIC9Gb250IC9TdWJ0eXBlIC9UeXBlMSAvQmFzZUZvbnQgL0hlbHZldGljYSA+PgplbmRvYmoKeHJlZgowIDYKMDAwMDAwMDAwMCA2NTUzNSBmIAowMDAwMDAwMDA5IDAwMDAwIG4gCjAwMDAwMDAwNTggMDAwMDAgbiAKMDAwMDAwMDExNSAwMDAwMCBuIAowMDAwMDAwMjQxIDAwMDAwIG4gCjAwMDAwMDAzOTUgMDAwMDAgbiAKdHJhaWxlcgo8PCAvU2l6ZSA2IC9Sb290IDEgMCBSID4+CnN0YXJ0eHJlZgo0NjUKJSVFT0YK'
PNG='iVBORw0KGgoAAAANSUhEUgAAAHgAAACWCAIAAACaSNt3AAABk0lEQVR42u3cy3HDQAxEQSThFJSskpUPujsFF7k/YrrqRdBHcgf1/fxqQYUANGiBBg2aAmjQAg0aNAXQoAUaNGiBBi3QoEELNGiBBg1aoEGv6f3z+n+g5/o+QryaER/LXS2JD+Su3srnWFdv4nO4K0R5u3XlKO+1rijljdaVprzLugKVt1iDbgp9iPJ664pVXmwNuh30gcorrUH3gj5WeZk1aNCgmymvsQYNGjRo0KBBgwYNGjRo0KBBgwYNGnQytO/RoEGD9hccNGgvlUB7Teo1qffRoEHbsFhl2RnaGVrO2oLbgrtu4F6HCzQu0Lip5EqYK2HxgQYNWqBBg0YAGrRAgwZNATRoz3ZNK2xYQINuAf0I5QXWoEGDbqk82xo0aNBdladagwYNurHyPGvQoEH3Vp5kDRo06PbKM6xBgwadoDzcGjRo0CHKY61BgwadozzQGjRo0FHKo6xBgwadpjzEGjRo0IHK961BgwadqXzTGjRo0LHKd6xBgwadrHzZGjRo0OHK16xBgw6HRnzNGvQi6D/UKau9WwLmFwAAAABJRU5ErkJggg=='
added=0
put() { if [ ! -e "$DIR/$1" ]; then echo "$2" | base64 -d | sudo tee "$DIR/$1" >/dev/null; added=$((added+1)); fi; }
put c384bb16a5b250ab88c7972b888cd5f3.pdf "${PDF}"
put ed7199c558ece898bcd3ab8d55760577.pdf "${PDF}"
put 6f7665dfa886e1f0d330f24bbb42eaaf.pdf "${PDF}"
put c15dc57374bd290b22424858db15e826.png "${PNG}"
put 8b896137ab20cf874e7b051201860906.pdf "${PDF}"
put 907be9034ebf232fc476e1cf56a53fc5.pdf "${PDF}"
put ec0be8f213157150dec20ed6a92399c5.pdf "${PDF}"
put 89f7077216f2bce4be73b919eab507b4.png "${PNG}"
put 70d12c9d4e54f325da3ecf1b69fc3a46.pdf "${PDF}"
put 852095b266bafa60d1658ea7fa867062.pdf "${PDF}"
put d2b058095308ee2f5a17b4a9b0b2d57e.pdf "${PDF}"
put e536d5e80863e6557c0d8276e8dab1d4.png "${PNG}"
put ab5a9c330cc22666f2d2c96e5a2256fb.pdf "${PDF}"
put baf9044958cc4ea97db15e1790871d8f.pdf "${PDF}"
put 62a70a81837c33fa2795c4e2c2247384.pdf "${PDF}"
put e7f80b2dcc5ca477babc3d9b9a06269b.png "${PNG}"
put 8bccd731699851acbdf25d942171d6ce.pdf "${PDF}"
put ec10412fa2e4389d77a1ee4e1c45d519.pdf "${PDF}"
put 216d84b5e677e0c296dd5aad9d95e46b.pdf "${PDF}"
put a900e742fce0c55c4039f93c29f2fac3.png "${PNG}"
put d91fcf8f59e939abdbfa43924fb1620d.pdf "${PDF}"
put faef22ec4803ca59d58bb79ca05d0ec3.pdf "${PDF}"
put 3517aa9ad29213be169695e761e5eb5c.pdf "${PDF}"
put f28b89e1fa1a506b54e0013fe0bb27c0.pdf "${PDF}"
put 2186da8fed5d177a04a7c632e9a1a8ce.pdf "${PDF}"
put 2b46734cbfa15108d6960a63eb05a6d7.png "${PNG}"
put 5e4194facd088a20a01bd7358e508df0.pdf "${PDF}"
put d5b60150f10bc04cad47877717e0eb83.pdf "${PDF}"
put 7f939a741d263529ac44f0c5ffdf99c4.pdf "${PDF}"
put 9608dada2db60827ce9d0cdaa4519ea8.png "${PNG}"
put 69707e838fa4e8af7ac895cf58c427ba.pdf "${PDF}"
put a3bf560220c5aee25ec896940c152dee.pdf "${PDF}"
put 5a4a31a020a0157659e5498ee960daad.png "${PNG}"
put 0df3c9dd8eac99810b234742ef088f87.pdf "${PDF}"
put 6cd7d6f4615b3dd0c8f107083b86fd08.pdf "${PDF}"
put bd2f34085fed04f0defb839f089a5bb7.pdf "${PDF}"
put ab172718d390d5b851d11ad61591be8f.png "${PNG}"
put 0ab8375fe12b37f13ed044360021c427.pdf "${PDF}"
put 78ddf4305b43284dff06433448423e09.pdf "${PDF}"
put ad4a544795492fc58bad214f44377a38.pdf "${PDF}"
put d02f55bb9e64c0f6a8f3cc91b07aa98c.png "${PNG}"
put 8dad47fc9a0560e3227790a72b49275a.pdf "${PDF}"
put a78a44e92e58790dec408a557fd1e234.pdf "${PDF}"
put dfc5442132f3d9c5fc3544fe5111e145.pdf "${PDF}"
put 042288377d3e1b3a4a0af458d702bef1.png "${PNG}"
put 69b11dd794c649a32cb944b542c71d54.pdf "${PDF}"
put c43814fc8f814398c423ca2850e86b9d.pdf "${PDF}"
put 887c66e282ee5862b36b2ef536812868.pdf "${PDF}"
put b47f561441a82eac4283c9f439e26afe.png "${PNG}"
put 7c57e362a398b1c79d91e48d0535dd11.pdf "${PDF}"
put 51d2df80174520f027cbdcbfbac01b83.pdf "${PDF}"
put 9f6009ab8b8209ab5bf84e6341321ef1.png "${PNG}"
put d86c695139cbaae27a3d079e0eae5479.pdf "${PDF}"
put 625ec3b46f55705a25ade148d6ebcef8.pdf "${PDF}"
put 1fe2eaafc9cbfe34dad2de62769eef6e.pdf "${PDF}"
put 67982d40ef6cf75d31dd46a220224da2.png "${PNG}"
sudo chown www-data:www-data "$DIR"/*.pdf "$DIR"/*.png 2>/dev/null || true
sudo chmod 640 "$DIR"/*.pdf "$DIR"/*.png 2>/dev/null || true
echo "Added $added of 56 sample files to $DIR"
