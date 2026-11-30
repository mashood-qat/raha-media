#!/bin/bash
# Raha Cool SEO update 30 Nov 2026 - upload changed files to S3 and refresh CloudFront
set -e
B=rahacool.com
BASE=https://raw.githubusercontent.com/mashood-qat/raha-media/main/site/rahacool-2026-11-30
W=$(mktemp -d); cd $W
FILES="llms.txt robots.txt sitemap.xml b25955a827d7ed7e4020cf6f8fbfdd25.txt ac-size-calculator/index.html brands/mitsubishi-electric/index.html guides/ac-size-guide-qatar/index.html split-ac-qatar/index.html ar/ac-size-calculator/index.html ar/brands/mitsubishi-electric/index.html ar/guides/ac-size-guide-qatar/index.html"
for f in $FILES; do mkdir -p $(dirname $f); curl -fsS -o $f "$BASE/$f"; done
echo "downloaded: $(ls -R | wc -l) entries"
for f in $FILES; do
  case $f in *.html) T="text/html";; *.xml) T="application/xml";; *) T="text/plain; charset=utf-8";; esac
  aws s3 cp "$f" "s3://$B/$f" --content-type "$T" --only-show-errors
  echo "uploaded $f"
done
D=$(aws cloudfront list-distributions --query "DistributionList.Items[?contains(join(',',Aliases.Items||\`[]\`),'rahacool.com')].Id" --output text)
echo "CloudFront: $D"
for id in $D; do aws cloudfront create-invalidation --distribution-id $id --paths "/*" --query 'Invalidation.[Id,Status]' --output text; done
echo "DEPLOY_DONE"
