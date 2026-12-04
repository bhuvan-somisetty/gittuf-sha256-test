# gittuf SHA-256 test

A small test of [gittuf](https://github.com/gittuf/gittuf) on a Git
repository that uses SHA-256 object IDs instead of SHA-1. This repository
itself was created with GitHub's SHA-256 option (preview), and its gittuf
metadata (`refs/gittuf/*`) is pushed here alongside `main`.

## What was tested

With gittuf built from `main` at `5dc1f7b4`:

- `gittuf trust init`, adding a policy key, `policy init`, adding a person and
  a rule protecting `main`, then staging and applying the policy
- a signed commit, `gittuf rsl record`, and `gittuf verify-ref main`
- pushing `main` and `refs/gittuf/*` to this repository, then `gittuf clone`
  and `gittuf verify-ref main` on the clone
- a second commit recorded with `gittuf rsl record --remote-name origin`, pulled
  into the clone with `gittuf rsl remote pull`, and verified there

All of these worked. When `main` was pushed without an RSL entry,
`gittuf verify-ref` failed with "current state of Git reference does not match
latest RSL entry", which is the expected result.

To see the gittuf refs, which GitHub does not list as branches:

```sh
git ls-remote https://github.com/bhuvan-somisetty/gittuf-sha256-test.git
```

## Running it yourself

`test-sha256.sh` repeats the same flow against a local SHA-256 bare remote, so
it does not need GitHub access. It needs Git 2.29 or newer, `ssh-keygen`, and
`gittuf` in `PATH`.

```sh
./test-sha256.sh
```

It ends with `all checks passed` if everything works, including the check that
`verify-ref` rejects a commit with no RSL entry.
