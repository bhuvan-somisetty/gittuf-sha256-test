#!/usr/bin/env bash
# Runs the gittuf flow on a SHA-256 repository and a local SHA-256 remote.
# Needs git >= 2.29, ssh-keygen and gittuf in PATH.
set -euo pipefail

work=$(mktemp -d)
cd "$work"
mkdir keys
for k in root policy developer; do
	ssh-keygen -q -t ecdsa -N "" -C "" -f "keys/$k"
done

git init -q --bare --object-format=sha256 -b main remote.git
git init -q --object-format=sha256 -b main repo
cd repo
git config user.name tester
git config user.email tester@example.com
git config gpg.format ssh
git config user.signingkey ../keys/developer
git remote add origin ../remote.git
echo "object format: $(git rev-parse --show-object-format)"

gittuf trust init -k ../keys/root
gittuf trust add-policy-key -k ../keys/root --policy-key ../keys/policy.pub
gittuf policy init -k ../keys/policy --policy-name targets
gittuf policy add-person -k ../keys/policy --person-ID developer --public-key ../keys/developer.pub
gittuf policy add-rule -k ../keys/policy --rule-name protect-main --rule-pattern git:refs/heads/main --authorize developer
gittuf policy stage --local-only
gittuf policy apply --local-only

echo hello > a.txt
git add a.txt
git commit -q -S -m "first commit"
gittuf rsl record main --local-only
git push -q origin main "refs/gittuf/*:refs/gittuf/*"
gittuf verify-ref main

cd ..
gittuf clone remote.git cloned
cd cloned
echo "clone object format: $(git rev-parse --show-object-format)"
gittuf verify-ref main

# main moved without an RSL entry, verification should fail
cd ../repo
echo again >> a.txt
git commit -q -S -am "unrecorded commit"
if gittuf verify-ref main 2>/dev/null; then
	echo "FAIL: verify-ref passed for an unrecorded commit"
	exit 1
fi
echo "verify-ref rejected the unrecorded commit as expected"
echo "all checks passed ($work)"
